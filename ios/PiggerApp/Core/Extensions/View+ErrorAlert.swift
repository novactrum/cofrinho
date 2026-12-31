import SwiftUI
import UIKit

// MARK: - 1. Framework de Tratamento Global de Erros (PiggerErrorMapper + Alert Modifiers)

/// Utilitário centralizado para normalizar qualquer `Error` no protocolo `AppErrorProtocol`
/// e classificar falhas transitórias de conectividade (modo offline resiliente).
public enum PiggerErrorMapper {
    public static func normalize(_ error: any Error) -> any AppErrorProtocol {
        if let appErr = error as? any AppErrorProtocol {
            return appErr
        }
        return NetworkError.unknown(reason: error.localizedDescription)
    }

    public static func isConnectivityIssue(_ error: any AppErrorProtocol) -> Bool {
        guard let netErr = error as? NetworkError else { return false }
        switch netErr {
        case .noConnection, .serverUnreachable, .timeout:
            return true
        default:
            return false
        }
    }

    public static func isConnectivityIssue(_ error: any Error) -> Bool {
        isConnectivityIssue(normalize(error))
    }
}

public extension View {
    /// Apresenta um alerta nativo padronizado do SwiftUI para erros específicos tipados.
    func handleAppError<E: AppErrorProtocol>(
        _ error: Binding<E?>,
        onDismiss: (() -> Void)? = nil
    ) -> some View {
        alert(
            error.wrappedValue?.errorDescription ?? "Ocorreu um erro",
            isPresented: Binding(
                get: { error.wrappedValue != nil },
                set: { isPresented in
                    if !isPresented {
                        error.wrappedValue = nil
                        onDismiss?()
                    }
                }
            )
        ) {
            Button("OK", role: .cancel) {
                error.wrappedValue = nil
                onDismiss?()
            }
        } message: {
            if let suggestion = error.wrappedValue?.recoverySuggestion {
                Text(suggestion)
            }
        }
    }

    /// Apresenta um alerta nativo padronizado para qualquer erro genérico que implemente `AppErrorProtocol`.
    func handleAnyAppError(
        _ error: Binding<(any AppErrorProtocol)?>,
        onDismiss: (() -> Void)? = nil
    ) -> some View {
        alert(
            error.wrappedValue?.errorDescription ?? "Ocorreu um erro",
            isPresented: Binding(
                get: { error.wrappedValue != nil },
                set: { isPresented in
                    if !isPresented {
                        error.wrappedValue = nil
                        onDismiss?()
                    }
                }
            )
        ) {
            Button("OK", role: .cancel) {
                error.wrappedValue = nil
                onDismiss?()
            }
        } message: {
            if let suggestion = error.wrappedValue?.recoverySuggestion {
                Text(suggestion)
            }
        }
    }
}
