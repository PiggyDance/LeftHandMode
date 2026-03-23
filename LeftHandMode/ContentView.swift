//
//  ContentView.swift
//  LeftHandMode
//
//  Created by 巴恩(常健飞) on 2026/3/23.
//

import SwiftUI

struct ContentView: View {
    @StateObject private var mouseSettings = MouseSettings()
    
    var body: some View {
        VStack(spacing: 30) {
            // 标题
            VStack(spacing: 10) {
                Image(systemName: "hand.raised.fingers.spread")
                    .font(.system(size: 60))
                    .foregroundColor(.blue)
                
                Text("左利手模式")
                    .font(.system(size: 28, weight: .bold))
                
                Text("鼠标左右键交换")
                    .font(.system(size: 14))
                    .foregroundColor(.gray)
            }
            
            Spacer()
            
            // 当前状态
            HStack {
                Circle()
                    .fill(mouseSettings.isLeftHandMode ? Color.green : Color.gray)
                    .frame(width: 12, height: 12)
                
                Text(mouseSettings.isLeftHandMode ? "左利手模式已启用" : "右利手模式（默认）")
                    .font(.system(size: 14, weight: .medium))
                
                Spacer()
            }
            .padding(12)
            .background(Color(.controlBackgroundColor))
            .cornerRadius(8)
            
            // 状态消息
            Text(mouseSettings.statusMessage)
                .font(.system(size: 12))
                .foregroundColor(.secondary)
            
            Spacer()
            
            // 切换按钮
            Button(action: {
                mouseSettings.toggleMouseButtons()
            }) {
                HStack {
                    Image(systemName: mouseSettings.isLeftHandMode ? "checkmark.circle.fill" : "circle")
                        .font(.system(size: 18))
                    
                    Text(mouseSettings.isLeftHandMode ? "禁用左利手模式" : "启用左利手模式")
                        .font(.system(size: 16, weight: .semibold))
                    
                    Spacer()
                }
                .frame(maxWidth: .infinity)
                .padding(16)
                .background(mouseSettings.isLeftHandMode ? Color.green : Color.blue)
                .foregroundColor(.white)
                .cornerRadius(10)
            }
            .buttonStyle(.plain)
        }
        .padding(30)
        .frame(minWidth: 400, minHeight: 450)
    }
}

#Preview {
    ContentView()
}
