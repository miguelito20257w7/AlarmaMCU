//
//  ContentView.swift
//  Alarma MCU
//
//  Created by Miguel Angel Salazar Garcia on 31/05/25.
//

import SwiftUI
import Foundation

// MARK: - Shared Data Model
class DatosCompartidos: ObservableObject {
    @Published var ipNodeMCUGuardada: String = ""
}

// MARK: - Constants
private let mensajeError: String = "La dirección IP no es válida :)"
private let mensajeExito: String = "¡IP Correcta! :)"

// MARK: - IP Validation Extension
extension String {
    func esIPValida() -> Bool {
        let componentes = self.components(separatedBy: ".")
        
        // Verificar que tenga exactamente 4 componentes
        guard componentes.count == 4 else { return false }
        
        // Verificar que cada componente sea un número entre 0-255
        for componente in componentes {
            guard let numero = Int(componente),
                  numero >= 0 && numero <= 255,
                  String(numero) == componente else { // Evita casos como "01" o "001"
                return false
            }
        }
        
        return true
    }
}

// MARK: - Message View Component
struct MessageView: View {
    let mensaje: String
    let color: Color
    
    var body: some View {
        Text(mensaje)
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 10)
                    .fill(color.opacity(0.8))
            )
            .foregroundColor(.white)
            .transition(.opacity.combined(with: .scale))
    }
}

// MARK: - Main Content View
struct ContentView: View {
    @EnvironmentObject var datos: DatosCompartidos
    
    // MARK: - State Variables
    @State private var ipNodeMCUTemporal: String = ""
    @State private var mostrarError: Bool = false
    @State private var ipCorrecta: Bool = false
    @State private var botonSiguiente: Bool = false
    @State private var isValidating: Bool = false
    
    // MARK: - Body
    var body: some View {
        NavigationView {
            VStack(spacing: 20) {
                headerSection
                ipInputSection
                saveButton
                savedIPSection
                messageSection
                nextButtonSection
            }
            .padding()
            .navigationBarHidden(true)
        }
    }
    
    // MARK: - View Components
    private var headerSection: some View {
        VStack(spacing: 8) {
            Text("Bienvenidos")
                .font(.largeTitle)
                .fontWeight(.heavy)
                .foregroundColor(.blue)
            
            Text("a la App de Alarma MCU")
                .font(.title2)
                .fontWeight(.medium)
                .foregroundColor(.gray)
            
            Text("¿Podrías poner la dirección IP de tu NodeMCU aquí abajo?")
                .font(.caption)
                .fontWeight(.light)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
        }
        .padding(.top)
    }
    
    private var ipInputSection: some View {
        HStack {
            Image(systemName: "wifi")
                .foregroundColor(.blue)
                .frame(width: 24)
            
            TextField("192.168.1.100", text: $ipNodeMCUTemporal)
                .keyboardType(.numbersAndPunctuation)
                .autocapitalization(.none)
                .disableAutocorrection(true)
                .padding()
                .background(Color(.systemGray6))
                .cornerRadius(10)
                .overlay(
                    RoundedRectangle(cornerRadius: 10)
                        .stroke(ipNodeMCUTemporal.esIPValida() ? Color.green : Color.clear, lineWidth: 2)
                )
        }
        .padding(.horizontal)
    }
    
    private var saveButton: some View {
        Button(action: validarYGuardarIP) {
            HStack {
                if isValidating {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: .white))
                        .scaleEffect(0.8)
                }
                Text(isValidating ? "Validando..." : "Guardar")
            }
            .frame(maxWidth: .infinity)
            .padding()
            .background(ipNodeMCUTemporal.isEmpty ? Color.gray : Color.blue)
            .foregroundColor(.white)
            .cornerRadius(10)
        }
        .disabled(ipNodeMCUTemporal.isEmpty || isValidating)
        .padding(.horizontal)
    }
    
    private var savedIPSection: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("Dirección IP guardada:")
                .font(.caption)
                .foregroundColor(.secondary)
            
            Text(datos.ipNodeMCUGuardada.isEmpty ? "Ninguna" : datos.ipNodeMCUGuardada)
                .font(.body)
                .fontWeight(.medium)
                .foregroundColor(datos.ipNodeMCUGuardada.isEmpty ? .secondary : .primary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal)
    }
    
    private var messageSection: some View {
        VStack {
            if mostrarError {
                MessageView(mensaje: mensajeError, color: .red)
            } else if ipCorrecta {
                MessageView(mensaje: mensajeExito, color: .green)
            }
        }
        .animation(.easeInOut(duration: 0.3), value: mostrarError)
        .animation(.easeInOut(duration: 0.3), value: ipCorrecta)
    }
    
    private var nextButtonSection: some View {
        Group {
            if botonSiguiente {
                NavigationLink(destination: ContentView2()) {
                    Text("Siguiente")
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.green)
                        .foregroundColor(.white)
                        .cornerRadius(10)
                }
                .padding(.horizontal)
                .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
        .animation(.easeInOut(duration: 0.5), value: botonSiguiente)
    }
    
    // MARK: - Methods
    private func validarYGuardarIP() {
        isValidating = true
        
        // Simular un pequeño delay para mostrar el loading
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            isValidating = false
            
            if ipNodeMCUTemporal.esIPValida() {
                withAnimation {
                    datos.ipNodeMCUGuardada = ipNodeMCUTemporal
                    mostrarError = false
                    ipCorrecta = true
                    botonSiguiente = true
                }
                
                // Ocultar mensaje de éxito después de 2 segundos
                DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                    withAnimation {
                        ipCorrecta = false
                    }
                }
            } else {
                withAnimation {
                    mostrarError = true
                    botonSiguiente = false
                }
                
                // Ocultar mensaje de error después de 3 segundos
                DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
                    withAnimation {
                        mostrarError = false
                    }
                }
            }
        }
    }
}

// MARK: - Preview
struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
            .environmentObject(DatosCompartidos())
    }
}
