import Foundation

/// The public Supabase settings the website also sends to every browser.
/// The anon key is public by design; row-level security protects each person's data.
enum Config {
    static let supabaseURL = URL(string: "https://flsjhozqlffhzyaeshpz.supabase.co")!
    static let supabaseAnonKey = "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImZsc2pob3pxbGZmaHp5YWVzaHB6Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NzU2MzA2OTMsImV4cCI6MjA5MTIwNjY5M30.-C9M43aPRodnb7P19eGipvwqFxjM1-lGLT8zxa2OzeY"
}
