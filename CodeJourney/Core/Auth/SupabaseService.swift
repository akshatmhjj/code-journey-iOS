import Foundation
import Supabase

/// One shared connection to Supabase. Every network call that needs the signed-in person goes through here.
enum SupabaseService {
    static let client = SupabaseClient(
        supabaseURL: Config.supabaseURL,
        supabaseKey: Config.supabaseAnonKey
    )
}
