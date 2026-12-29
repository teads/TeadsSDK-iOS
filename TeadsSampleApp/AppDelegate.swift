//
//  AppDelegate.swift
//  TeadsSampleApp
//
//  Created by Jérémy Grosjean on 28/09/2017.
//  Copyright © 2018 Teads. All rights reserved.
//

import TeadsSDK
import UIKit

@UIApplicationMain
class AppDelegate: UIResponder, UIApplicationDelegate {
    func application(_: UIApplication, didFinishLaunchingWithOptions _: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        // Partner key is required for Feed and Recommendations placements.
        Teads.configure(with: "iOSSampleApp2014")
        Teads.testMode = true
        let launchedBefore = UserDefaults.standard.bool(forKey: "launchedBefore")
        if !launchedBefore {
            let defaults = UserDefaults.standard
            defaults.set(84242, forKey: "PID")
            defaults.set(true, forKey: "launchedBefore")
        }
        return true
    }
}
