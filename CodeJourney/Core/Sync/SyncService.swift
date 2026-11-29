import Foundation
import SwiftData
import Supabase

/// Keeps the path and skill progress in step with the website for a signed-in person.
/// Every function does nothing when nobody is signed in, so the app still works offline and without an account.
enum SyncService {
    private struct SkillRow: Encodable {
        let user_id: String
        let skill_slug: String
        let status: String
        let updated_at: String
    }

    private struct PathRow: Encodable {
        let user_id: String
        let role_slug: String
        let updated_at: String
    }

    private struct RemoteSkill: Decodable {
        let skill_slug: String
        let status: String
    }

    private struct RemotePath: Decodable {
        let role_slug: String
    }

    /// The signed-in person's id as text, or nil when nobody is signed in.
    private static func currentUserID() async -> String? {
        try? await SupabaseService.client.auth.session.user.id.uuidString
    }

    private static func now() -> String {
        Date.now.formatted(.iso8601)
    }

    /// Sends the chosen path to the server. Replaces the server's path, as the website does.
    static func pushPath(roleSlug: String) async {
        guard let userID = await currentUserID() else { return }
        let row = PathRow(user_id: userID, role_slug: roleSlug, updated_at: now())
        do {
            try await SupabaseService.client.from("user_paths")
                .upsert(row, onConflict: "user_id")
                .execute()
        } catch {
            print("Sync: could not save path: \(error)")
        }
    }

    /// Sends one skill's state. Done is saved as "done". Not done removes the row, which is the website's "to do".
    static func pushSkill(slug: String, done: Bool) async {
        guard let userID = await currentUserID() else { return }
        do {
            if done {
                let row = SkillRow(user_id: userID, skill_slug: slug, status: "done", updated_at: now())
                try await SupabaseService.client.from("user_skill_status")
                    .upsert(row, onConflict: "user_id,skill_slug")
                    .execute()
            } else {
                try await SupabaseService.client.from("user_skill_status")
                    .delete()
                    .eq("user_id", value: userID)
                    .eq("skill_slug", value: slug)
                    .execute()
            }
        } catch {
            print("Sync: could not save skill \(slug): \(error)")
        }
    }

    /// Runs when someone signs in. The server's path wins if it has one. Skills done on either side count as done.
    /// Anything done on this phone that the server lacks is sent up.
    static func reconcile(context: ModelContext) async {
        guard let userID = await currentUserID() else { return }
        do {
            let client = SupabaseService.client
            let remotePaths: [RemotePath] = try await client.from("user_paths")
                .select("role_slug")
                .eq("user_id", value: userID)
                .execute()
                .value
            let remoteSkills: [RemoteSkill] = try await client.from("user_skill_status")
                .select("skill_slug, status")
                .eq("user_id", value: userID)
                .execute()
                .value

            // Path
            let localPaths = try context.fetch(FetchDescriptor<PathSelection>())
            if let serverRole = remotePaths.first?.role_slug {
                if localPaths.first?.roleSlug != serverRole {
                    for path in localPaths {
                        context.delete(path)
                    }
                    context.insert(PathSelection(roleSlug: serverRole))
                }
            } else if let localRole = localPaths.first?.roleSlug {
                await pushPath(roleSlug: localRole)
            }

            // Skills
            let serverDone = Set(remoteSkills.filter { $0.status == "done" }.map(\.skill_slug))
            let localRecords = try context.fetch(FetchDescriptor<SkillProgress>())
            for slug in serverDone {
                if let record = localRecords.first(where: { $0.skillSlug == slug }) {
                    if record.completedAt == nil {
                        record.completedAt = .now
                    }
                } else {
                    let record = SkillProgress(skillSlug: slug)
                    record.completedAt = .now
                    context.insert(record)
                }
            }
            for record in localRecords where record.isDone && !serverDone.contains(record.skillSlug) {
                await pushSkill(slug: record.skillSlug, done: true)
            }

            try context.save()
        } catch {
            print("Sync: could not load progress: \(error)")
        }
    }
}
