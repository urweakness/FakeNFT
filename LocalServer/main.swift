//
//  main.swift
//  LocalServer
//
//  Created by Superior Warden on 26.01.2026.
//

import Foundation

let fm = FileManager.default
let bundleDir = Bundle.main.resourceURL?.path ?? Bundle.main.bundlePath
let scriptName = "send_otp.scpt"
let scriptPath = (bundleDir as NSString).appendingPathComponent(scriptName)

guard fm.fileExists(atPath: scriptPath)
else {
	print("Script not found: \(scriptPath)")
	exit(1)
}

let server = LocalServer.shared
server.start(otpSendScriptPath: scriptPath)

RunLoop.main.run()
