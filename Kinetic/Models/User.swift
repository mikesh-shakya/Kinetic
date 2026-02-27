//
//  User.swift
//  Kinetic
//
//  Created by Mikesh on 22/02/26.
//

import Foundation

struct User: Codable {
    var name: String
    var email: String
    var hasCompletedOnboarding: Bool
    var createdAt: Date
    
    init(name: String, email: String) {
        self.name = name
        self.email = email
        self.hasCompletedOnboarding = true
        self.createdAt = Date()
    }
}

class UserManager {
    static let shared = UserManager()
    
    private let userKey = "current_user"
    private let hasLaunchedKey = "has_launched_before"
    
    var currentUser: User? {
        get {
            guard let data = UserDefaults.standard.data(forKey: userKey),
                  let user = try? JSONDecoder().decode(User.self, from: data) else {
                return nil
            }
            return user
        }
        set {
            if let user = newValue,
               let data = try? JSONEncoder().encode(user) {
                UserDefaults.standard.set(data, forKey: userKey)
            } else {
                UserDefaults.standard.removeObject(forKey: userKey)
            }
        }
    }
    
    var hasLaunchedBefore: Bool {
        get { UserDefaults.standard.bool(forKey: hasLaunchedKey) }
        set { UserDefaults.standard.set(newValue, forKey: hasLaunchedKey) }
    }
    
    var isLoggedIn: Bool {
        currentUser != nil
    }
    
    func login(name: String, email: String) {
        let user = User(name: name, email: email)
        currentUser = user
        hasLaunchedBefore = true
    }
    
    func logout() {
        currentUser = nil
    }
    
    private init() {}
}
