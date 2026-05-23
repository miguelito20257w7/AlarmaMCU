import SwiftUI

// MARK: - AlarmScreen (Pantalla principal de alarmas)
struct AlarmScreen: View {
    @EnvironmentObject var datos: DatosCompartidos

    @State private var alarmas: [Alarma] = []
    @State private var mostrarAgregarAlarma = false
    @State private var mensajeEstado: String? = nil

    var body: some View {
        Group {
            if alarmas.isEmpty {
                emptyStateView
            } else {
                listaAlarmas
            }
        }
        .navigationTitle("Mis Alarmas")
        .navigationBarTitleDisplayMode(.large)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button(action: { mostrarAgregarAlarma = true }) {
                    Image(systemName: "plus")
                        .fontWeight(.semibold)
                }
            }
        }
        .sheet(isPresented: $mostrarAgregarAlarma) {
            AgregarAlarmaView { nueva in
                alarmas.append(nueva)
                enviarAlarmaANodeMCU(nueva)
            }
        }
        .overlay(alignment: .bottom) {
            if let mensaje = mensajeEstado {
                Text(mensaje)
                    .padding(.horizontal, 20)
                    .padding(.vertical, 12)
                    .background(Color.black.opacity(0.75))
                    .foregroundColor(.white)
                    .cornerRadius(20)
                    .padding(.bottom, 30)
                    .transition(.opacity.combined(with: .move(edge: .bottom)))
            }
        }
        .animation(.easeInOut(duration: 0.3), value: mensajeEstado)
    }

    // MARK: - Views
    private var emptyStateView: some View {
        VStack(spacing: 16) {
            Spacer()
            Image(systemName: "alarm.waves.left.and.right")
                .font(.system(size: 64))
                .foregroundColor(.secondary)
            Text("Sin alarmas")
                .font(.title2)
                .fontWeight(.semibold)
            Text("Toca el botón + para agregar tu primera alarma")
                .font(.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
            Spacer()
        }
    }

    private var listaAlarmas: some View {
        List {
            ForEach($alarmas) { $alarma in
                AlarmaRow(alarma: $alarma) {
                    actualizarEstadoEnNodeMCU(alarma)
                }
            }
            .onDelete { indices in
                indices.forEach { eliminarAlarmaEnNodeMCU(alarmas[$0]) }
                alarmas.remove(atOffsets: indices)
            }
        }
        .listStyle(.insetGrouped)
    }

    // MARK: - Network
    private func enviarAlarmaANodeMCU(_ alarma: Alarma) {
        guard let url = URL(string: "http://\(datos.ipNodeMCUGuardada)/agregar") else { return }
        var request = URLRequest(url: url, timeoutInterval: 8)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        let body: [String: Any] = [
            "id": alarma.id.uuidString,
            "hora": alarma.hora,
            "minutos": alarma.minutos,
            "nombre": alarma.nombre,
            "estado": alarma.estado
        ]
        request.httpBody = try? JSONSerialization.data(withJSONObject: body)
        URLSession.shared.dataTask(with: request) { _, _, _ in
            DispatchQueue.main.async { mostrarMensaje("✓ Alarma enviada al dispositivo") }
        }.resume()
    }

    private func actualizarEstadoEnNodeMCU(_ alarma: Alarma) {
        guard let url = URL(string: "http://\(datos.ipNodeMCUGuardada)/estado/\(alarma.id.uuidString)") else { return }
        var request = URLRequest(url: url, timeoutInterval: 8)
        request.httpMethod = "PUT"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try? JSONSerialization.data(withJSONObject: ["estado": alarma.estado])
        URLSession.shared.dataTask(with: request) { _, _, _ in }.resume()
    }

    private func eliminarAlarmaEnNodeMCU(_ alarma: Alarma) {
        guard let url = URL(string: "http://\(datos.ipNodeMCUGuardada)/eliminar/\(alarma.id.uuidString)") else { return }
        var request = URLRequest(url: url, timeoutInterval: 8)
        request.httpMethod = "DELETE"
        URLSession.shared.dataTask(with: request) { _, _, _ in }.resume()
    }

    private func mostrarMensaje(_ texto: String) {
        mensajeEstado = texto
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) {
            mensajeEstado = nil
        }
    }
}

// MARK: - Alarm Row
struct AlarmaRow: View {
    @Binding var alarma: Alarma
    let onToggle: () -> Void

    var body: some View {
        HStack(spacing: 16) {
            VStack(alignment: .leading, spacing: 4) {
                Text(alarma.nombre.isEmpty ? "Alarma" : alarma.nombre)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                Text("\(alarma.hora):\(alarma.minutos)")
                    .font(.title2)
                    .fontWeight(.semibold)
                    .foregroundColor(alarma.estado ? .primary : .secondary)
            }
            Spacer()
            Toggle("", isOn: $alarma.estado)
                .labelsHidden()
                .onChange(of: alarma.estado) { _ in onToggle() }
        }
        .padding(.vertical, 4)
        .opacity(alarma.estado ? 1.0 : 0.5)
    }
}

// MARK: - Agregar Alarma Sheet
struct AgregarAlarmaView: View {
    @Environment(\.dismiss) private var dismiss
    let onAgregar: (Alarma) -> Void

    @State private var nombre: String = ""
    @State private var hora: Int = 8
    @State private var minutos: Int = 0

    var body: some View {
        NavigationView {
            Form {
                Section("Nombre") {
                    TextField("Ej: Despertador, Pastillas…", text: $nombre)
                }
                Section("Hora") {
                    Picker("Hora", selection: $hora) {
                        ForEach(0..<24, id: \.self) { h in
                            Text(String(format: "%02d", h)).tag(h)
                        }
                    }
                    .pickerStyle(.wheel)
                }
                Section("Minutos") {
                    Picker("Minutos", selection: $minutos) {
                        ForEach(Array(stride(from: 0, through: 55, by: 5)), id: \.self) { m in
                            Text(String(format: "%02d", m)).tag(m)
                        }
                    }
                    .pickerStyle(.wheel)
                }
            }
            .navigationTitle("Nueva Alarma")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancelar") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Agregar") {
                        let nueva = Alarma(
                            hora: String(format: "%02d", hora),
                            minutos: String(format: "%02d", minutos),
                            estado: true,
                            nombre: nombre.isEmpty ? "Alarma" : nombre
                        )
                        onAgregar(nueva)
                        dismiss()
                    }
                }
            }
        }
    }
}

// MARK: - Preview
struct AlarmScreen_Previews: PreviewProvider {
    static var previews: some View {
        NavigationView {
            AlarmScreen()
                .environmentObject(DatosCompartidos())
        }
    }
}
