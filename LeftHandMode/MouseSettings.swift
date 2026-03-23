//
//  MouseSettings.swift
//  LeftHandMode
//
//  Created by 巴恩(常健飞) on 2026/3/23.
//

import Foundation
import Combine
import AppKit
import IOKit
import IOKit.hidsystem

class MouseSettings: ObservableObject {
    @Published var isLeftHandMode = false
    @Published var statusMessage = "准备就绪"
    
    private var appFocusObserver: NSObjectProtocol?
    
    // kIOHIDButtonMode_ReverseLeftRightClicks = 1 (左利手)
    // kIOHIDButtonMode_EnableRightClick = 2 (正常右利手)
    private let kLeftHandMode: Int32 = 1
    private let kRightHandMode: Int32 = 2
    
    init() {
        checkCurrentMouseMode()
        setupAppFocusObserver()
    }
    
    deinit {
        if let observer = appFocusObserver {
            NotificationCenter.default.removeObserver(observer)
        }
    }
    
    /// 设置应用获得焦点时的监听器，用于同步状态
    private func setupAppFocusObserver() {
        appFocusObserver = NotificationCenter.default.addObserver(
            forName: NSApplication.didBecomeActiveNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            self?.checkCurrentMouseMode()
        }
    }
    
    /// 获取 IOHIDSystem 连接句柄
    private func openHIDSystem() -> io_connect_t? {
        let service = IOServiceGetMatchingService(
            kIOMainPortDefault,
            IOServiceMatching(kIOHIDSystemClass)
        )
        guard service != IO_OBJECT_NULL else { return nil }
        defer { IOObjectRelease(service) }
        
        var connect: io_connect_t = IO_OBJECT_NULL
        let result = IOServiceOpen(service, mach_task_self_, UInt32(kIOHIDParamConnectType), &connect)
        guard result == KERN_SUCCESS else { return nil }
        return connect
    }
    
    /// 读取当前系统鼠标按键模式
    func checkCurrentMouseMode() {
        guard let connect = openHIDSystem() else {
            statusMessage = "无法连接到 HID 系统"
            return
        }
        defer { IOServiceClose(connect) }
        
        var mode: Int32 = kRightHandMode
        IOHIDGetMouseButtonMode(connect, &mode)
        
        DispatchQueue.main.async {
            self.isLeftHandMode = (mode == self.kLeftHandMode)
        }
    }
    
    /// 交换鼠标左右键
    func toggleMouseButtons() {
        guard let connect = openHIDSystem() else {
            statusMessage = "无法连接到 HID 系统"
            return
        }
        defer { IOServiceClose(connect) }
        
        let targetMode: Int32 = isLeftHandMode ? kRightHandMode : kLeftHandMode
        let result = IOHIDSetMouseButtonMode(connect, targetMode)
        
        if result == KERN_SUCCESS {
            isLeftHandMode.toggle()
            statusMessage = isLeftHandMode ? "已切换为左利手模式" : "已切换为右利手模式"
        } else {
            statusMessage = "切换失败 (错误码: \(result))"
        }
    }
}
