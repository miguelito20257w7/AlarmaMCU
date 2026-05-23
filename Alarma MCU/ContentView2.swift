//
//  ContentView2.swift
//  Alarma MCU
//
//  Created by Miguel Angel Salazar Garcia on 31/05/25.
//

import SwiftUI

// MARK: - Connection States
enum EstadoConexion {
    case conectando
    case conectado
    case error(String)
    case timeout
}

// MARK: - Constants
private let timeoutDuration: TimeInterval = 10.0
private let retryDelay: TimeInterval = 2.0

// MARK: - Error Messages
private struct MensajesError {
    static let urlInvalida = "La dirección IP no es válida"
    static let timeoutConexion = "Tiempo de espera agotado. ¿Está encendido el NodeMCU?"
    static let errorRed = "Error de conexión. Verifica tu red WiFi"
    static let respuestaInvalida = "El NodeMCU no responde correctamente"
}

// MARK: - Connection Status View Component
struct ConnectionStatusView: View {
    let estado: EstadoConexion
    let onRetry: () -> Void
    
    var body: some View {
        VStack(spacing: 20) {
            switch estado {
            case .conectando:
                conectandoView
            case .conectado:
                conectadoView
            case .error(let mensaje):
                errorView(mensaje: mensaje)
            case .timeout:
                timeoutView
            }
        }
    }
    
    private var conectandoView: some View {
        VStack(spacing: 20) {
            ProgressView()
                .progressViewStyle(CircularProgressViewStyle(tint: .blue))
                .scaleEffect(2)
            
            Text("Conectando con el NodeMCU...")
                .font(.title2)
                .fontWeight(.medium)
                .foregroundColor(.primary)
            
            Text("Por favor espere...")
                .font(.body)
                .foregroundColor(.secondary)
        }
    }
    
    private var conectadoView: some View {
        VStack(spacing: 20) {
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 60))
                .foregroundColor(.green)
            
            Text("¡Conexión exitosa!")
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(.green)
        }
    }
    
    private func errorView(mensaje: String) -> some View {
        VStack(spacing: 20) {
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.system(size: 60))
                .foregroundColor(.red)
            
            Text("Error de conexión")
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(.red)
            
            Text(mensaje)
                .font(.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
            
            Button(action: onRetry) {
                Text("Reintentar")
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.blue)
                    .foregroundColor(.white)
                    .cornerRadius(10)
            }
            .padding(.horizontal, 40)
        }
    }
    
    private var timeoutView: some View {
        VStack(spacing: 20) {
            Image(systemName: "clock.badge.exclamationmark")
                .font(.system(size: 60))
                .foregroundColor(.orange)
            
            Text("Tiempo agotado")
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(.orange)
            
            Text(MensajesError.timeoutConexion)
                .font(.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
            
            Button(action: onRetry) {
                Text("Reintentar")
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.orange)
                    .foregroundColor(.white)
                    .cornerRadius(10)
            }
            .padding(.horizontal, 40)
        }
    }
}

// MARK: - Main Content View 2
struct ContentView2: View {
    @EnvironmentObject var datos: DatosCompartidos
    
    // MARK: - State Variables
    @State private var estadoConexion: EstadoConexion = .conectando
    @State private var navegar = false
    @State private var timeoutTimer: Timer?
    @State private var intentosRealizados = 0
    
    // MARK: - Constants
    private let maximoIntentos = 3
    
    // MARK: - Body
    var body: some View {
        VStack(spacing: 40) {
            headerSection

            ConnectionStatusView(estado: estadoConexion) {
                reintentar()
            }

            Spacer()

            ipInfoSection

            // NavigationLink invisible para la navegación
            NavigationLink(destination: AlarmScreen(), isActive: $navegar) {
                EmptyView()
            }
        }
        .padding()
        .navigationTitle("Conectando")
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(estadoConexion == .conectando)
        .onAppear {
            iniciarConexion()
        }
        .onDisappear {
            cancelarTimeout()
        }
    }
    
    // MARK: - View Components
    private var headerSection: some View {
        VStack(spacing: 8) {
            Image(systemName: "wifi.router")
                .font(.system(size: 40))
                .foregroundColor(.blue)
            
            Text("NodeMCU")
                .font(.title)
                .fontWeight(.bold)
                .foregroundColor(.primary)
        }
        .padding(.top, 20)
    }
    
    private var ipInfoSection: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("Conectando a:")
                .font(.caption)
                .foregroundColor(.secondary)
            
            Text(datos.ipNodeMCUGuardada)
                .font(.body)
                .fontWeight(.medium)
                .foregroundColor(.primary)
            
            if intentosRealizados > 0 {
                Text("Intento \(intentosRealizados)/\(maximoIntentos)")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(10)
    }
    
    // MARK: - Methods
    private func iniciarConexion() {
        estadoConexion = .conectando
        intentosRealizados += 1
        
        // Configurar timeout
        configurarTimeout()
        
        // Intentar conexión
        verificarConexion()
    }
    
    private func reintentar() {
        guard intentosRealizados < maximoIntentos else {
            estadoConexion = .error("Se alcanzó el máximo de intentos (\(maximoIntentos))")
            return
        }
        
        cancelarTimeout()
        
        // Delay antes de reintentar
        DispatchQueue.main.asyncAfter(deadline: .now() + retryDelay) {
            iniciarConexion()
        }
    }
    
    private func configurarTimeout() {
        timeoutTimer = Timer.scheduledTimer(withTimeInterval: timeoutDuration, repeats: false) { _ in
            DispatchQueue.main.async {
                if case .conectando = estadoConexion {
                    estadoConexion = .timeout
                }
            }
        }
    }
    
    private func cancelarTimeout() {
        timeoutTimer?.invalidate()
        timeoutTimer = nil
    }
    
    private func verificarConexion() {
        guard let url = URL(string: "http://\(datos.ipNodeMCUGuardada)/estado") else {
            estadoConexion = .error(MensajesError.urlInvalida)
            return
        }
        
        var request = URLRequest(url: url)
        request.timeoutInterval = timeoutDuration
        request.httpMethod = "GET"
        
        URLSession.shared.dataTask(with: request) { data, response, error in
            DispatchQueue.main.async {
                cancelarTimeout()
                
                // Verificar si hubo error
                if let error = error {
                    let mensaje = error.localizedDescription.contains("timed out")
                        ? MensajesError.timeoutConexion
                        : MensajesError.errorRed
                    estadoConexion = .error(mensaje)
                    return
                }
                
                // Verificar respuesta HTTP
                if let httpResponse = response as? HTTPURLResponse {
                    guard httpResponse.statusCode == 200 else {
                        estadoConexion = .error("Error HTTP: \(httpResponse.statusCode)")
                        return
                    }
                }
                
                // Verificar datos de respuesta
                guard let data = data,
                      let respuesta = String(data: data, encoding: .utf8) else {
                    estadoConexion = .error(MensajesError.respuestaInvalida)
                    return
                }
                
                // Verificar respuesta esperada
                if respuesta.trimmingCharacters(in: .whitespacesAndNewlines).uppercased() == "OK" {
                    estadoConexion = .conectado
                    
                    // Navegar después de mostrar éxito brevemente
                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                        navegar = true
                    }
                } else {
                    estadoConexion = .error("Respuesta inesperada: \(respuesta)")
                }
            }
        }.resume()
    }
}

// MARK: - Preview
struct ContentView2_Previews: PreviewProvider {
    static var previews: some View {
        ContentView2()
            .environmentObject(DatosCompartidos())
    }
}
