import SwiftUI
import UIKit

// MARK: - 3. Framework POO de Avisos de Ajuda (?) Permanentes & Spotlight Apple HIG

/// Identificadores canônicos de ações disparadas a partir de links ou atalhos nos avisos de ajuda.
public enum HelpActionTag: Sendable {
    public static let launchIncome = "launch_income"
    public static let launchExpense = "launch_expense"
    public static let goToStatement = "go_to_statement"
}

/// Segmento tipado para compor textos de ajuda com hiperlinks interativos sem boilerplate.
public enum HelpTextSegment: Hashable, Sendable {
    case plain(String)
    case link(label: String, actionTag: String, color: Color)
}

/// Ação rápida listada em estilo agrupado Apple HIG dentro do spotlight de ajuda.
public struct HelpQuickAction: Identifiable, Equatable, Sendable {
    public let id: String
    public let title: String
    public let subtitle: String
    public let systemImage: String
    public let tintColor: Color
    public let actionTag: String

    public init(
        id: String? = nil,
        title: String,
        subtitle: String,
        systemImage: String,
        tintColor: Color,
        actionTag: String
    ) {
        self.id = id ?? "\(actionTag)_\(title)"
        self.title = title
        self.subtitle = subtitle
        self.systemImage = systemImage
        self.tintColor = tintColor
        self.actionTag = actionTag
    }
}

/// Contrato POO para qualquer aviso/tutorial contextual acionado por botões "?".
public protocol HelpNoticeProtocol: Identifiable, Sendable {
    var id: String { get }
    var badgeTitle: String { get }
    var headline: String { get }
    var systemImage: String { get }
    var accentColor: Color { get }
    var segments: [HelpTextSegment] { get }
    var quickActions: [HelpQuickAction] { get }
    var dismissButtonTitle: String { get }
}

/// Modelo concreto reutilizável de aviso de ajuda no padrão Pigger.
public struct HelpNoticeItem: HelpNoticeProtocol, Equatable, Sendable {
    public let id: String
    public let badgeTitle: String
    public let headline: String
    public let systemImage: String
    public let accentColor: Color
    public let segments: [HelpTextSegment]
    public let quickActions: [HelpQuickAction]
    public let dismissButtonTitle: String

    public init(
        id: String,
        badgeTitle: String,
        headline: String,
        systemImage: String,
        accentColor: Color = .blue,
        segments: [HelpTextSegment],
        quickActions: [HelpQuickAction] = [],
        dismissButtonTitle: String = "Entendi"
    ) {
        self.id = id
        self.badgeTitle = badgeTitle
        self.headline = headline
        self.systemImage = systemImage
        self.accentColor = accentColor
        self.segments = segments
        self.quickActions = quickActions
        self.dismissButtonTitle = dismissButtonTitle
    }

    /// Constrói `AttributedString` com links internos roteados pelo `HelpSpotlightOverlayView`.
    public func renderedAttributedText() -> AttributedString {
        var combined = AttributedString()
        for segment in segments {
            switch segment {
            case .plain(let text):
                combined.append(AttributedString(text))
            case .link(let label, let actionTag, let color):
                var part = AttributedString(label)
                part.link = URL(string: "pigger-help://action/\(actionTag)")
                part.foregroundColor = color
                part.underlineStyle = .single
                part.font = .body.weight(.semibold)
                combined.append(part)
            }
        }
        return combined
    }
}

/// Catálogo centralizado de avisos de ajuda reutilizáveis nas telas do Pigger.
public enum HelpNoticeCatalog {
    public static let myMoney = HelpNoticeItem(
        id: "home_my_money",
        badgeTitle: "Meu dinheiro",
        headline: "Acompanhe seu saldo em tempo real",
        systemImage: "wallet.pass.fill",
        accentColor: .blue,
        segments: [
            .plain("Aqui fica o seu saldo disponível, adicione um lançamento de "),
            .link(label: "RECEITA", actionTag: HelpActionTag.launchIncome, color: .green),
            .plain(" e lançamentos de "),
            .link(label: "GASTO", actionTag: HelpActionTag.launchExpense, color: .red),
            .plain(" para visualizar a movimentação do seu dinheiro.")
        ],
        quickActions: [
            HelpQuickAction(
                title: "Lançar uma Receita",
                subtitle: "Salário, Pix recebido ou entrada extra",
                systemImage: "arrow.down.left.circle.fill",
                tintColor: .green,
                actionTag: HelpActionTag.launchIncome
            ),
            HelpQuickAction(
                title: "Lançar um Gasto",
                subtitle: "Compras do dia, cartão ou contas",
                systemImage: "arrow.up.right.circle.fill",
                tintColor: .red,
                actionTag: HelpActionTag.launchExpense
            )
        ]
    )

    public static let cashflowChart = HelpNoticeItem(
        id: "home_cashflow_chart",
        badgeTitle: "Gastos x Receita",
        headline: "Compare entradas e saídas",
        systemImage: "chart.bar.xaxis",
        accentColor: .blue,
        segments: [
            .plain("Este gráfico compara o total de "),
            .link(label: "RECEITA", actionTag: HelpActionTag.launchIncome, color: .green),
            .plain(" contra os seus lançamentos de "),
            .link(label: "GASTO", actionTag: HelpActionTag.launchExpense, color: .red),
            .plain(". Use o seletor acima das barras para alternar entre o acumulado geral e o mês atual.")
        ],
        quickActions: [
            HelpQuickAction(
                title: "Adicionar Receita",
                subtitle: "Somar nova entrada no comparativo",
                systemImage: "arrow.down.left.circle.fill",
                tintColor: .green,
                actionTag: HelpActionTag.launchIncome
            ),
            HelpQuickAction(
                title: "Adicionar Gasto",
                subtitle: "Registrar uma nova despesa",
                systemImage: "arrow.up.right.circle.fill",
                tintColor: .red,
                actionTag: HelpActionTag.launchExpense
            )
        ]
    )

    public static let statementOverview = HelpNoticeItem(
        id: "transactions_statement_help",
        badgeTitle: "Extrato Inteligente",
        headline: "Navegue pelos seus dias e edite com gestos",
        systemImage: "list.bullet.rectangle.portrait.fill",
        accentColor: .blue,
        segments: [
            .plain("Deslize o card de resumo ou use os botões da barra superior para alternar entre dias com lançamentos. Em qualquer linha, deslize para a direita para editar (laranja) ou para a esquerda para excluir (vermelho) e ocultar.")
        ],
        quickActions: [
            HelpQuickAction(
                title: "Nova Receita",
                subtitle: "Registrar entrada diretamente no extrato",
                systemImage: "arrow.down.left.circle.fill",
                tintColor: .green,
                actionTag: HelpActionTag.launchIncome
            ),
            HelpQuickAction(
                title: "Novo Gasto",
                subtitle: "Registrar despesa à vista ou parcelada",
                systemImage: "arrow.up.right.circle.fill",
                tintColor: .red,
                actionTag: HelpActionTag.launchExpense
            )
        ]
    )

    public static let goalsPreview = HelpNoticeItem(
        id: "goals_overview_help",
        badgeTitle: "Metas & Objetivos",
        headline: "Planejamento de economia inteligente",
        systemImage: "target",
        accentColor: .green,
        segments: [
            .plain("Enquanto preparamos seus objetivos dedicados de metas, registre suas "),
            .link(label: "RECEITAS", actionTag: HelpActionTag.launchIncome, color: .green),
            .plain(" e controle seus "),
            .link(label: "GASTOS", actionTag: HelpActionTag.launchExpense, color: .red),
            .plain(" para construir reserva mensal.")
        ],
        quickActions: [
            HelpQuickAction(
                title: "Registrar Receita",
                subtitle: "Aporte de entrada no seu saldo",
                systemImage: "arrow.down.left.circle.fill",
                tintColor: .green,
                actionTag: HelpActionTag.launchIncome
            )
        ]
    )
}

/// Botão "?" permanente e reutilizável para acionar qualquer `HelpNoticeItem`.
public struct HelpNoticeTriggerButton: View {
    public let notice: HelpNoticeItem
    public let onTrigger: (HelpNoticeItem) -> Void

    public init(
        notice: HelpNoticeItem,
        onTrigger: @escaping (HelpNoticeItem) -> Void
    ) {
        self.notice = notice
        self.onTrigger = onTrigger
    }

    public var body: some View {
        Button {
            let haptic = UIImpactFeedbackGenerator(style: .light)
            haptic.impactOccurred()
            onTrigger(notice)
        } label: {
            Image(systemName: "questionmark.circle.fill")
                .font(.system(size: 21, weight: .semibold))
                .symbolRenderingMode(.hierarchical)
                .foregroundStyle(notice.accentColor)
                .frame(width: 34, height: 34)
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Ajuda sobre \(notice.badgeTitle)")
    }
}

/// Overlay full-screen Apple HIG com `.ultraThinMaterial`, SF Symbols animados e ações contextuais.
public struct HelpSpotlightOverlayView: View {
    @Environment(\.colorScheme) private var colorScheme
    @State private var symbolBounceTrigger: Bool = false

    public let notice: HelpNoticeItem
    public let onSelectActionTag: (String) -> Void
    public let onDismiss: () -> Void

    public init(
        notice: HelpNoticeItem,
        onSelectActionTag: @escaping (String) -> Void,
        onDismiss: @escaping () -> Void
    ) {
        self.notice = notice
        self.onSelectActionTag = onSelectActionTag
        self.onDismiss = onDismiss
    }

    public var body: some View {
        ZStack {
            Rectangle()
                .fill(.ultraThinMaterial)
                .ignoresSafeArea()
                .overlay {
                    Color.black
                        .opacity(colorScheme == .dark ? 0.36 : 0.14)
                        .ignoresSafeArea()
                }
                .onTapGesture {
                    let haptic = UISelectionFeedbackGenerator()
                    haptic.selectionChanged()
                    onDismiss()
                }

            VStack(alignment: .leading, spacing: 22) {
                HStack(alignment: .top) {
                    ZStack {
                        Circle()
                            .fill(notice.accentColor.opacity(colorScheme == .dark ? 0.22 : 0.12))
                            .frame(width: 52, height: 52)

                        Image(systemName: notice.systemImage)
                            .font(.system(size: 24, weight: .semibold))
                            .symbolRenderingMode(.hierarchical)
                            .foregroundStyle(notice.accentColor)
                            .symbolEffect(.bounce.up.byLayer, value: symbolBounceTrigger)
                    }

                    Spacer()

                    Button {
                        let haptic = UISelectionFeedbackGenerator()
                        haptic.selectionChanged()
                        onDismiss()
                    } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 13, weight: .bold))
                            .foregroundStyle(.secondary)
                            .frame(width: 32, height: 32)
                            .background(Color.primary.opacity(0.07))
                            .clipShape(Circle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Fechar ajuda")
                }

                VStack(alignment: .leading, spacing: 10) {
                    Text(notice.badgeTitle)
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(notice.accentColor)
                        .textCase(.uppercase)
                        .tracking(0.6)

                    Text(notice.headline)
                        .font(.title2.bold())
                        .foregroundStyle(.primary)
                        .fixedSize(horizontal: false, vertical: true)

                    Text(notice.renderedAttributedText())
                        .font(.body)
                        .lineSpacing(4)
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                        .tint(.primary)
                        .environment(\.openURL, OpenURLAction { url in
                            let prefix = "pigger-help://action/"
                            if url.absoluteString.hasPrefix(prefix) {
                                let actionTag = String(url.absoluteString.dropFirst(prefix.count))
                                onSelectActionTag(actionTag)
                                return .handled
                            }
                            return .systemAction
                        })
                }

                if !notice.quickActions.isEmpty {
                    VStack(spacing: 0) {
                        ForEach(Array(notice.quickActions.enumerated()), id: \.element.id) { index, quickAction in
                            if index > 0 {
                                Divider()
                                    .padding(.leading, 58)
                            }
                            spotlightActionRow(quickAction)
                        }
                    }
                    .background(Color(.secondarySystemGroupedBackground).opacity(colorScheme == .dark ? 0.72 : 0.85))
                    .clipShape(.rect(cornerRadius: 18, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                            .stroke(Color.primary.opacity(0.06), lineWidth: 1)
                    )
                }

                PiggerButton(
                    title: notice.dismissButtonTitle,
                    role: .editorialCapsule,
                    size: .large,
                    hapticStyle: .light
                ) {
                    onDismiss()
                }
            }
            .padding(24)
            .frame(maxWidth: 420)
            .background(.regularMaterial)
            .clipShape(.rect(cornerRadius: 30, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 30, style: .continuous)
                    .stroke(
                        LinearGradient(
                            colors: [
                                Color.white.opacity(colorScheme == .dark ? 0.22 : 0.65),
                                Color.white.opacity(0.04)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 1
                    )
            )
            .shadow(color: Color.black.opacity(colorScheme == .dark ? 0.45 : 0.16), radius: 32, y: 14)
            .padding(.horizontal, 20)
        }
        .onAppear {
            symbolBounceTrigger.toggle()
        }
    }

    private func spotlightActionRow(_ quickAction: HelpQuickAction) -> some View {
        Button {
            let haptic = UIImpactFeedbackGenerator(style: .medium)
            haptic.impactOccurred()
            onSelectActionTag(quickAction.actionTag)
        } label: {
            HStack(spacing: 14) {
                Image(systemName: quickAction.systemImage)
                    .font(.system(size: 28))
                    .symbolRenderingMode(.hierarchical)
                    .foregroundStyle(quickAction.tintColor)

                VStack(alignment: .leading, spacing: 2) {
                    Text(quickAction.title)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.primary)
                    Text(quickAction.subtitle)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }

                Spacer()

                Image(systemName: "chevron.right")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.tertiary)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 13)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

public extension View {
    /// Aplica blur óptico e profundidade na view raiz e apresenta qualquer `HelpNoticeItem` em tela cheia.
    func piggerHelpOverlay(
        activeNotice: Binding<HelpNoticeItem?>,
        reduceMotion: Bool = false,
        onAction: @escaping (String) -> Void
    ) -> some View {
        let isShowing = activeNotice.wrappedValue != nil
        let motion: Animation = reduceMotion
            ? .easeInOut(duration: 0.2)
            : .spring(duration: 0.42, bounce: 0.16)

        return self
            .blur(radius: isShowing ? 14 : 0)
            .scaleEffect(isShowing ? 0.97 : 1.0)
            .allowsHitTesting(!isShowing)
            .animation(motion, value: activeNotice.wrappedValue?.id)
            .overlay {
                if let notice = activeNotice.wrappedValue {
                    HelpSpotlightOverlayView(
                        notice: notice,
                        onSelectActionTag: { actionTag in
                            withAnimation(reduceMotion ? .easeInOut(duration: 0.2) : .spring(duration: 0.32, bounce: 0.12)) {
                                activeNotice.wrappedValue = nil
                            }
                            onAction(actionTag)
                        },
                        onDismiss: {
                            withAnimation(reduceMotion ? .easeInOut(duration: 0.2) : .spring(duration: 0.34, bounce: 0.12)) {
                                activeNotice.wrappedValue = nil
                            }
                        }
                    )
                    .transition(.opacity.combined(with: .scale(scale: 0.94)))
                    .zIndex(100)
                }
            }
            .animation(motion, value: activeNotice.wrappedValue?.id)
    }
}
