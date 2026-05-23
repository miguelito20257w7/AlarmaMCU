//
//  Alarma_MCUApp.swift
//  Alarma MCU
//
//  Created by Miguel Angel Salazar Garcia on 31/05/25.
//

//interfaz grafica
import SwiftUI
@main
struct Alarma_MCUApp: App {
    
    @StateObject var datos = DatosCompartidos()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(datos)// esta vaina es muy importante para que se puedan compartir variables entrw archivos
        }
    }
}

//declarando variables para las alarmas
struct Alarma: Identifiable, Codable {
    var id: UUID = UUID()
    var hora: String
    var minutos: String
    var estado: Bool
    var nombre: String
}


