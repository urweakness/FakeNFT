//
//  LocalOTPSender.swift
//  iOS-FakeNFT-Extended
//
//  Created by Superior Warden on 22.02.2026.
//

import Foundation

final class LocalOTPSender {
	static func sendOTPViaAppleScript(scriptPath: String, phoneNumber: String, code: String) throws {
		let executableURL = Bundle.main.executableURL
		let scriptURL = executableURL?.deletingLastPathComponent().appendingPathComponent("send_otp.scpt")
		
		guard let scriptPath = scriptURL?.path, FileManager.default.fileExists(atPath: scriptPath) else {
				print("Ошибка: Скрипт не найден по пути: \(scriptURL?.path ?? "unknown")")
				return
			}
		
		let process = Process()
		process.executableURL = URL(fileURLWithPath: "/usr/bin/osascript")
		process.arguments = [scriptPath, phoneNumber, code]
		
		// Настройка вывода (чтобы не спамить в консоль сервера)
		let pipe = Pipe()
		process.standardOutput = pipe
		
		let errorPipe = Pipe()
		process.standardError = errorPipe
		
		do {
			try process.run()
			process.waitUntilExit()
			
			if process.terminationStatus != 0 {
				let errorData = errorPipe.fileHandleForReading.readDataToEndOfFile()
				let errorString = String(data: errorData, encoding: .utf8) ?? "Unknown AppleScript Error"
				print("AppleScript execution failed: \(errorString)")
				// Можно выбросить кастомную ошибку здесь
			}
			// Не ждем завершения (.waitUntilExit), чтобы не фризить HTTP-ответ сервера
		} catch {
			print("Ошибка запуска скрипта: \(error)")
			throw error
		}
	}
}
