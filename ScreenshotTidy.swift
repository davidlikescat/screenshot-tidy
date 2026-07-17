// ScreenshotTidy.swift
// 메뉴바 아이콘 없는 백그라운드 스크린샷 정리기 (reorx ScreenshotOrganizer 대체).
//  - ~/Desktop 를 폴링해서 스크린샷/녹화 파일을 날짜 폴더로 이동
//  - 스크린샷 -> ~/Desktop/YYYY/MM/
//  - 화면 녹화 -> ~/Desktop/recordings/YYYY/MM/
//  - 메뉴바/Dock 아이콘 전혀 없음 (.accessory + NSStatusItem 미생성)
// 안전장치: 엄격한 파일명 패턴만, 최상위 파일만, 2초 이상 안정된 파일만 이동.

import AppKit

// =============== 설정 ===============
let DESKTOP = ("~/Desktop" as NSString).expandingTildeInPath
let RECORDINGS_SUB = "recordings"
let POLL_INTERVAL = 3.0           // 폴링 주기(초)
let SETTLE: TimeInterval = 2.0    // 파일이 이 시간 이상 변경 없을 때만 이동(쓰는 중 방지)
let LOG_PATH = ("~/Library/Logs/screenshot-tidy.log" as NSString).expandingTildeInPath

// macOS 스크린샷/녹화 파일명 접두사 (영문/한글 모두)
let SHOT_PREFIXES = ["Screenshot ", "Screen Shot ", "스크린샷 "]
let REC_PREFIXES  = ["Screen Recording ", "화면 기록 "]
let SHOT_EXTS = ["png"]
let REC_EXTS  = ["mov", "mp4"]
// ====================================

func logLine(_ s: String) {
    let f = DateFormatter(); f.dateFormat = "yyyy-MM-dd HH:mm:ss"
    let line = "[\(f.string(from: Date()))] \(s)\n"
    guard let data = line.data(using: .utf8) else { return }
    let url = URL(fileURLWithPath: LOG_PATH)
    if let h = try? FileHandle(forWritingTo: url) {
        h.seekToEndOfFile(); h.write(data); try? h.close()
    } else {
        try? FileManager.default.createDirectory(
            at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
        try? data.write(to: url)
    }
}

enum Kind { case shot, recording }

func classify(_ name: String) -> Kind? {
    let ext = (name as NSString).pathExtension.lowercased()
    if REC_PREFIXES.contains(where: { name.hasPrefix($0) }) && REC_EXTS.contains(ext) { return .recording }
    if SHOT_PREFIXES.contains(where: { name.hasPrefix($0) }) && SHOT_EXTS.contains(ext) { return .shot }
    return nil
}

// 파일명에서 YYYY, MM 추출 (없으면 파일 날짜)
func yearMonth(name: String, fallback: Date) -> (String, String) {
    if let r = name.range(of: #"(\d{4})-(\d{2})-(\d{2})"#, options: .regularExpression) {
        let parts = name[r].split(separator: "-")
        if parts.count >= 2 { return (String(parts[0]), String(parts[1])) }
    }
    let f = DateFormatter()
    f.dateFormat = "yyyy"; let y = f.string(from: fallback)
    f.dateFormat = "MM";   let m = f.string(from: fallback)
    return (y, m)
}

func uniqueDest(dir: String, name: String) -> String {
    let fm = FileManager.default
    var candidate = (dir as NSString).appendingPathComponent(name)
    if !fm.fileExists(atPath: candidate) { return candidate }
    let base = (name as NSString).deletingPathExtension
    let ext = (name as NSString).pathExtension
    var i = 1
    repeat {
        let newName = ext.isEmpty ? "\(base) (\(i))" : "\(base) (\(i)).\(ext)"
        candidate = (dir as NSString).appendingPathComponent(newName)
        i += 1
    } while fm.fileExists(atPath: candidate)
    return candidate
}

final class TidyAgent: NSObject, NSApplicationDelegate {
    var timer: Timer?

    func applicationDidFinishLaunching(_ note: Notification) {
        logLine("ScreenshotTidy started (poll \(POLL_INTERVAL)s, desktop=\(DESKTOP))")
        tick()
        timer = Timer.scheduledTimer(withTimeInterval: POLL_INTERVAL, repeats: true) { [weak self] _ in
            self?.tick()
        }
    }

    func tick() {
        let fm = FileManager.default
        guard let items = try? fm.contentsOfDirectory(atPath: DESKTOP) else {
            // 접근 권한 없으면 여기서 막힘 (TCC: 데스크탑 폴더 접근 허용 필요)
            return
        }
        let now = Date()
        for name in items {
            guard let kind = classify(name) else { continue }            // 패턴 안 맞으면 건너뜀
            let src = (DESKTOP as NSString).appendingPathComponent(name)

            var isDir: ObjCBool = false
            guard fm.fileExists(atPath: src, isDirectory: &isDir), !isDir.boolValue else { continue }

            guard let attrs = try? fm.attributesOfItem(atPath: src),
                  let mtime = attrs[.modificationDate] as? Date,
                  now.timeIntervalSince(mtime) >= SETTLE else { continue }   // 쓰는 중인 파일 제외

            let created = (attrs[.creationDate] as? Date) ?? mtime
            let (y, m) = yearMonth(name: name, fallback: created)

            let destDir: String
            switch kind {
            case .recording: destDir = "\(DESKTOP)/\(RECORDINGS_SUB)/\(y)/\(m)"
            case .shot:      destDir = "\(DESKTOP)/\(y)/\(m)"
            }

            do {
                try fm.createDirectory(atPath: destDir, withIntermediateDirectories: true)
                let dest = uniqueDest(dir: destDir, name: name)
                try fm.moveItem(atPath: src, toPath: dest)
                let shortDir = destDir.replacingOccurrences(of: "\(DESKTOP)/", with: "")
                logLine("Moved \(name) -> \(shortDir)/")
            } catch {
                logLine("ERROR moving \(name): \(error.localizedDescription)")
            }
        }
    }
}

// ---- main: 아이콘 없는 백그라운드 에이전트 ----
let agent = TidyAgent()
let app = NSApplication.shared
app.delegate = agent
app.setActivationPolicy(.accessory)   // Dock 아이콘 없음. NSStatusItem 미생성 → 메뉴바 아이콘도 없음.
app.run()
