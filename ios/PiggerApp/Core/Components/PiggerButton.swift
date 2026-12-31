import SwiftUI
import UIKit

// MARK: - 2. Framework POO de Botões Reutilizáveis (PiggerButton & PiggerChipButton)

/// Papéis semânticos globais para botões no Pigger, preservando as regras canônicas de cor:
/// Editar = Laranja, Excluir = Vermelho, Receita = Verde, Gasto/Primário = Índigo/Azul.
public enum PiggerButtonSemanticRole: Sendable, Equatable {
    case primary
    case heroGradient
    case income
    case expense
    case edit
    case editTinted
    case destructive
    case destructiveTinted
    case neutral
    case editorialCapsule
}

/// Tamanhos ergonômicos padronizados (Apple HIG >= 44pt em ações principais).
public enum PiggerButtonSize: Sendable, Equatable {
    case compact
    case regular
    case large
    case hero
}

/// Botão orientado a objetos reutilizável com suporte a subtítulo, ícone, loading spinner e feedback háptico.
public struct PiggerButton: View {
    public let title: String
    public let subtitle: String?
    public let systemImage: String?
    public let trailingSystemImage: String?
    public let role: PiggerButtonSemanticRole
    public let size: PiggerButtonSize
    public let isLoading: Bool
    public let isFullWidth: Bool
    public let hapticStyle: UIImpactFeedbackGenerator.FeedbackStyle
    public let action: () -> Void

    public init(
        title: String,
        subtitle: String? = nil,
        systemImage: String? = nil,
        trailingSystemImage: String? = nil,
        role: PiggerButtonSemanticRole = .primary,
        size: PiggerButtonSize = .regular,
        isLoading: Bool = false,
        isFullWidth: Bool = true,
        hapticStyle: UIImpactFeedbackGenerator.FeedbackStyle = .medium,
        action: @escaping () -> Void
    ) {
        self.title = title
        self.subtitle = subtitle
        self.systemImage = systemImage
        self.trailingSystemImage = trailingSystemImage
        self.role = role
        self.size = size
        self.isLoading = isLoading
        self.isFullWidth = isFullWidth
        self.hapticStyle = hapticStyle
        self.action = action
    }

    private var cornerRadius: CGFloat {
        switch size {
        case .compact: return 10
        case .regular: return 12
        case .large: return 14
        case .hero: return 18
        }
    }

    private var verticalPadding: CGFloat {
        switch size {
        case .compact: return 8
        case .regular: return 12
        case .large: return 14
        case .hero: return 16
        }
    }

    private var horizontalPadding: CGFloat {
        switch size {
        case .compact: return 12
        case .regular: return 16
        case .large: return 22
        case .hero: return 18
        }
    }

    private var foregroundColor: Color {
        switch role {
        case .primary, .heroGradient, .income, .expense, .edit, .destructive:
            return .white
        case .editTinted:
            return .orange
        case .destructiveTinted:
            return .red
        case .neutral:
            return .primary
        case .editorialCapsule:
            return Color(.systemBackground)
        }
    }

    @ViewBuilder
    private var backgroundView: some View {
        switch role {
        case .heroGradient:
            LinearGradient(
                colors: [
                    Color.blue,
                    Color(red: 0.25, green: 0.35, blue: 0.92)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        case .primary:
            Color.blue
        case .income:
            Color.green
        case .expense:
            Color(red: 0.31, green: 0.27, blue: 0.90)
        case .edit:
            Color.orange
        case .editTinted:
            Color.orange.opacity(0.14)
        case .destructive:
            Color.red
        case .destructiveTinted:
            Color.red.opacity(0.14)
        case .neutral:
            Color(.secondarySystemBackground)
        case .editorialCapsule:
            Color.primary
        }
    }

    private var shadowColor: Color {
        switch role {
        case .heroGradient: return Color.blue.opacity(0.28)
        case .primary: return Color.blue.opacity(0.24)
        case .income: return Color.green.opacity(0.28)
        case .expense: return Color(red: 0.31, green: 0.27, blue: 0.90).opacity(0.32)
        case .edit: return Color.orange.opacity(0.25)
        case .destructive: return Color.red.opacity(0.25)
        case .editTinted, .destructiveTinted, .neutral, .editorialCapsule: return .clear
        }
    }

    public var body: some View {
        Button {
            let haptic = UIImpactFeedbackGenerator(style: hapticStyle)
            haptic.impactOccurred()
            action()
        } label: {
            Group {
                if size == .hero {
                    heroContent
                } else {
                    standardContent
                }
            }
            .padding(.horizontal, horizontalPadding)
            .padding(.vertical, verticalPadding)
            .frame(maxWidth: isFullWidth ? .infinity : nil)
            .background(backgroundView)
            .foregroundStyle(foregroundColor)
            .clipShape(
                role == .editorialCapsule
                ? AnyShape(Capsule())
                : AnyShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
            )
            .shadow(color: shadowColor, radius: size == .hero ? 10 : 8, y: 4)
        }
        .buttonStyle(.plain)
        .disabled(isLoading)
    }

    private var standardContent: some View {
        HStack(spacing: 8) {
            if isFullWidth { Spacer(minLength: 0) }
            if isLoading {
                ProgressView()
                    .tint(foregroundColor)
            } else {
                if let systemImage {
                    Image(systemName: systemImage)
                        .font(.subheadline.weight(.bold))
                }
                Text(title)
                    .font(size == .compact ? .subheadline.weight(.semibold) : .headline.weight(.bold))
                if let trailingSystemImage {
                    Image(systemName: trailingSystemImage)
                        .font(.subheadline.bold())
                }
            }
            if isFullWidth { Spacer(minLength: 0) }
        }
    }

    private var heroContent: some View {
        HStack(spacing: 14) {
            if let systemImage {
                ZStack {
                    Circle()
                        .fill(Color.white.opacity(0.2))
                        .frame(width: 44, height: 44)
                    Image(systemName: systemImage)
                        .font(.system(size: 20, weight: .bold))
                        .foregroundStyle(.white)
                }
            }

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.headline.bold())
                    .foregroundStyle(foregroundColor)
                if let subtitle {
                    Text(subtitle)
                        .font(.caption)
                        .foregroundStyle(foregroundColor.opacity(0.86))
                }
            }

            Spacer()

            if let trailingSystemImage {
                Image(systemName: trailingSystemImage)
                    .font(.subheadline.bold())
                    .foregroundStyle(foregroundColor.opacity(0.9))
            }
        }
    }
}

/// Chip selecionável reutilizável para barras de navegação e filtros temporais.
public struct PiggerChipButton: View {
    public let title: String
    public let isSelected: Bool
    public let isMonospacedDigits: Bool
    public let accentColor: Color
    public let action: () -> Void

    public init(
        title: String,
        isSelected: Bool,
        isMonospacedDigits: Bool = false,
        accentColor: Color = .blue,
        action: @escaping () -> Void
    ) {
        self.title = title
        self.isSelected = isSelected
        self.isMonospacedDigits = isMonospacedDigits
        self.accentColor = accentColor
        self.action = action
    }

    public var body: some View {
        Button {
            let haptic = UIImpactFeedbackGenerator(style: .light)
            haptic.impactOccurred()
            action()
        } label: {
            Text(title)
                .font(isMonospacedDigits ? .caption.bold().monospacedDigit() : .caption.bold())
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(isSelected ? accentColor : Color(.systemBackground))
                .foregroundStyle(isSelected ? Color.white : Color.primary)
                .clipShape(.rect(cornerRadius: 16, style: .continuous))
                .shadow(color: Color.black.opacity(0.04), radius: 2, y: 1)
        }
        .buttonStyle(.plain)
    }
}
