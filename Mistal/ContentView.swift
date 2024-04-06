//
//  ContentView.swift
//  Mistal
//
//  Created by Alaap Joshi on 4/6/24.
//

import SwiftUI

struct ContentView: View {
    var body: some View {
        TabView {
            PhotosView()
                .tabItem {
                    Image(systemName: "photo")
                    Text("Photo viewing")
                }
            CanvasDrawingExample()
                .tabItem {
                    Image(systemName: "pencil")
                    Text("Art")
                }
            
            ContentView2()
                .tabItem {
                    Image(systemName: "photo")
                    Text("Transfer")
                }
            

            ContentView6()
                .tabItem {
                    Image(systemName: "photo")
                    Text("Photo viewing")
                }
        }
    }
    
}
