import AppKit
import SwiftUI
import UniformTypeIdentifiers

struct PaneCard: Seen {
    static func columns(_ n: Int) -> Int { n <= 4 ? max(1, n) : n <= 8 ? 4 : 5 }
    static func box(_ n: Int) -> CGSize {
        switch n { case ...1: CGSize(width: 296, height: 186); case 2: CGSize(width: 248, height: 156); case 3: CGSize(width: 212, height: 134); case 4: CGSize(width: 196, height: 124); default: CGSize(width: 172, height: 108) }
    }
    static func fit(_ box: CGSize, _ sizes: [CGSize]) -> CGSize {
        let tall = sizes.map { $0.width > 1 && $0.height > 1 ? $0.height * min(box.width / $0.width, box.height / $0.height) : box.height }.max() ?? box.height
        return CGSize(width: box.width, height: min(box.height, max(84, tall.rounded(.up))))
    }
    var lit: CGWindowID?
    var tool: Int?
    var seen: some View {
        let set = Panes.shared.now, shown = Array(set.list.prefix(Panes.most)), n = Self.columns(shown.count), box = Self.fit(Self.box(shown.count), shown.map(\.frame.size)), lit = lit ?? Panes.shared.mark
        let wide = set.canSee ? Double(n) * (box.width + 14) - 2 : 300
        VStack(alignment: .leading, spacing: 2) {
            if set.canSee {
                ForEach(Array(stride(from: 0, to: shown.count, by: n)), id: \.self) { at in
                    HStack(alignment: .top, spacing: 2) { ForEach(shown[at..<min(at + n, shown.count)]) { PaneTile(pane: $0, path: set.path, box: box, lit: lit == $0.id, canMove: set.canMove, tool: tool) } }
                }
            } else {
                ForEach(shown) { PaneRow(pane: $0, path: set.path, lit: lit == $0.id, canMove: set.canMove) }
            }
            if set.list.count > shown.count { Text(tr("và \(set.list.count - shown.count) cửa sổ nữa", "and \(set.list.count - shown.count) more")).font(.system(size: 12)).foregroundStyle(Theme.dim).padding(.horizontal, 10).padding(.vertical, 4) }
            if !set.pairs.isEmpty {
                Divider().padding(.horizontal, 8).padding(.vertical, 4)
                ForEach(set.pairs.prefix(3)) { PairRow(pair: $0, wide: wide) }
            }
            if !set.canSee {
                Divider().padding(.horizontal, 8).padding(.vertical, 4)
                HStack(spacing: 10) {
                    Text(tr("Cần quyền Ghi màn hình để hiện ảnh cửa sổ.", "Window pictures need the Screen Recording permission.")).font(.system(size: 12)).foregroundStyle(Theme.dim).fixedSize(horizontal: false, vertical: true)
                    Spacer(minLength: 0)
                    Button(tr("Bật", "Turn on")) { Peek.shared.hide(now: true); if !ScreenAccess.shared.ask(nil) { ScreenAccess.shared.open() } }.controlSize(.small)
                }.padding(.horizontal, 10).padding(.bottom, 6).frame(width: 300)
            }
            if !Facts.shared.of(set.path).isBlank { AppLine(path: set.path).padding(.horizontal, 10).padding(.top, 1).padding(.bottom, 6).frame(width: wide) }
        }.padding(4)
    }
}

struct PaneTouch: ViewModifier {
    var pane: Pane; var path: String
    @Binding var over: Bool
    @State private var isAimed = false
    func body(content: Content) -> some View {
        content.contentShape(Rectangle())
            .onHover { isIn in
                over = isIn
                if isIn { Panes.shared.over = pane; Glimpse.shared.aim(pane) } else { if Panes.shared.over?.id == pane.id { Panes.shared.over = nil }; Glimpse.shared.rest(pane.id) }
            }
            .onTapGesture { Panes.shared.open(pane) }
            .gesture(DragGesture(minimumDistance: 8, coordinateSpace: .global).onChanged { _ in Carry.shared.move(pane, path) }.onEnded { _ in Carry.shared.end() })
            .onDrop(of: [.fileURL], isTargeted: $isAimed) { _ in
                let files = NSPasteboard(name: .drag).readObjects(forClasses: [NSURL.self], options: [.urlReadingFileURLsOnly: true]) as? [URL] ?? []
                guard !files.isEmpty else { return false }
                Panes.shared.give(pane, files); return true
            }
            .onChange(of: isAimed) { over = isAimed }
            .accessibilityLabel(pane.title).accessibilityAddTraits(.isButton)
    }
}

struct PaneTile: Seen {
    var pane: Pane; var path: String; var box: CGSize; var lit = false; var canMove = true; var tool: Int?
    @State private var over = false
    var seen: some View {
        let isLit = over || lit, icon = Image(nsImage: Apps.shared.icon(path)).resizable().interpolation(.high)
        VStack(alignment: .leading, spacing: 5) {
            HStack(spacing: 6) {
                icon.frame(width: 17, height: 17)
                Text(pane.title).font(.system(size: 12.5, weight: .medium)).lineLimit(1).truncationMode(.tail)
                Spacer(minLength: 0)
                PaneClose(pane: pane, isShown: isLit)
            }.frame(height: 20)
            ZStack {
                if let i = pane.image {
                    Image(nsImage: i).resizable().interpolation(.high).scaledToFit()
                        .clipShape(RoundedRectangle(cornerRadius: 7, style: .continuous))
                        .overlay { RoundedRectangle(cornerRadius: 7, style: .continuous).strokeBorder(.primary.opacity(0.14), lineWidth: 0.5) }
                        .shadow(color: .black.opacity(0.18), radius: 4, y: 2)
                } else {
                    RoundedRectangle(cornerRadius: 7, style: .continuous).fill(.primary.opacity(0.06))
                    icon.frame(width: 46, height: 46).offset(y: pane.isResting || isLit ? -10 : 0)
                }
                if isLit, canMove {
                    PaneTools(pane: pane, lit: lit ? tool : nil).frame(maxHeight: .infinity, alignment: .bottom).padding(.bottom, 8)
                } else if pane.isResting {
                    Text(tr("Đang thu nhỏ", "Minimized")).font(.system(size: 11, weight: .medium)).foregroundStyle(.white).padding(.horizontal, 8).padding(.vertical, 3)
                        .background(.black.opacity(0.58), in: Capsule()).frame(maxHeight: .infinity, alignment: .bottom).padding(.bottom, 7)
                }
            }.frame(width: box.width, height: box.height)
        }
        .frame(width: box.width).padding(6)
        .background(.primary.opacity(isLit ? 0.1 : 0), in: RoundedRectangle(cornerRadius: 11, style: .continuous))
        .accessibilityElement(children: .contain).modifier(PaneTouch(pane: pane, path: path, over: $over))
    }
}

struct PaneRow: Seen {
    var pane: Pane; var path: String; var lit = false; var canMove = true
    @State private var over = false
    var seen: some View {
        HStack(spacing: 8) {
            Image(nsImage: Apps.shared.icon(path)).resizable().interpolation(.high).frame(width: 18, height: 18)
            Text(pane.title).font(.system(size: 13)).lineLimit(1).opacity(pane.isResting ? 0.6 : 1)
            Spacer(minLength: 0)
            if over || lit, canMove { PaneTools(pane: pane, isBare: true) }
            PaneClose(pane: pane, isShown: over || lit)
        }
        .padding(.horizontal, 10).frame(width: 300, height: 32)
        .background(.primary.opacity(over || lit ? 0.1 : 0), in: RoundedRectangle(cornerRadius: 9, style: .continuous))
        .modifier(PaneTouch(pane: pane, path: path, over: $over))
    }
}

struct PaneTools: Seen {
    var pane: Pane; var isBare = false; var lit: Int?
    @State private var over: Int?
    var seen: some View {
        let last = Stand.allCases.count, hasMore = NSScreen.screens.count > 1, at = over ?? lit
        HStack(spacing: isBare ? 0 : 1) {
            ForEach(Array(Stand.allCases.enumerated()), id: \.offset) { n, s in cell(n, s.symbol, s.title, at, n == 0 ? .topLeading : .top) { Panes.shared.stand(pane, s) } }
            if hasMore { cell(last, "display.2", tr("Sang màn hình kia", "Other display"), at, .topTrailing) { away() } }
        }
        .padding(isBare ? 0 : 3)
        .background(.black.opacity(isBare ? 0 : 0.68), in: RoundedRectangle(cornerRadius: 10, style: .continuous))
    }
    private func cell(_ n: Int, _ symbol: String, _ title: String, _ at: Int?, _ side: Alignment, _ run: @escaping () -> Void) -> some View {
        Button(action: run) {
            Image(systemName: symbol).font(.system(size: isBare ? 11.5 : 13, weight: .medium)).foregroundStyle(isBare ? Color.primary.opacity(0.78) : .white).frame(width: isBare ? 23 : 30, height: isBare ? 22 : 24)
                .background((isBare ? Color.primary : .white).opacity(at == n ? isBare ? 0.14 : 0.26 : 0), in: RoundedRectangle(cornerRadius: 7, style: .continuous)).contentShape(Rectangle())
        }
        .buttonStyle(.plain).onHover { over = $0 ? n : over == n ? nil : over }
        .overlay(alignment: side) {
            if at == n, !isBare {
                Text(title).font(.system(size: 11, weight: .medium)).foregroundStyle(.white).fixedSize().padding(.horizontal, 8).padding(.vertical, 3).background(.black.opacity(0.68), in: Capsule()).offset(y: -27).allowsHitTesting(false)
            }
        }
        .help(isBare ? title : "").accessibilityLabel(title)
    }
    private func away() {
        let desks = Place.desks()
        guard desks.count > 2 else { Panes.shared.send(pane); return }
        let m = NSMenu(), here = Place.home(pane.frame, desks); m.autoenablesItems = false
        for d in desks where d != here { m.act(d.name, "display") { Panes.shared.send(pane, to: d) } }
        Peek.shared.isHeld = true
        m.popUp(positioning: nil, at: NSEvent.mouseLocation, in: nil)
        Peek.shared.isHeld = false
    }
}

struct PairRow: Seen {
    var pair: Pair; var wide: Double
    @State private var over = false
    var seen: some View {
        let paths = [pair.left.pid, pair.right.pid].map { pid in Apps.shared.running.first { $0.pid == pid }?.path ?? "" }, names = paths.map { Apps.shared.name($0) }
        HStack(spacing: 9) {
            HStack(spacing: 1.5) {
                ForEach(Array(paths.enumerated()), id: \.offset) { n, p in
                    UnevenRoundedRectangle(topLeadingRadius: n == 0 ? 5 : 1.5, bottomLeadingRadius: n == 0 ? 5 : 1.5, bottomTrailingRadius: n == 1 ? 5 : 1.5, topTrailingRadius: n == 1 ? 5 : 1.5, style: .continuous)
                        .fill(.primary.opacity(0.13)).frame(width: 22, height: 26).overlay { Image(nsImage: Apps.shared.icon(p)).resizable().interpolation(.high).frame(width: 16, height: 16) }
                }
            }
            VStack(alignment: .leading, spacing: 1) {
                Text(names[0] == names[1] ? tr("Hai cửa sổ \(names[0])", "Two \(names[0]) windows") : tr("\(names[0]) và \(names[1])", "\(names[0]) and \(names[1])")).font(.system(size: 12.5, weight: .medium)).lineLimit(1)
                Text(tr("Hiện lại cạnh nhau", "Bring back side by side")).font(.system(size: 11)).foregroundStyle(Theme.dim).lineLimit(1)
            }
            Spacer(minLength: 0)
        }
        .padding(.horizontal, 8).padding(.vertical, 6).frame(width: wide)
        .background(.primary.opacity(over ? 0.1 : 0), in: RoundedRectangle(cornerRadius: 10, style: .continuous))
        .contentShape(Rectangle()).onHover { over = $0 }.onTapGesture { Panes.shared.bring(pair) }
        .accessibilityElement(children: .combine).accessibilityAddTraits(.isButton)
    }
}

struct PaneClose: Seen {
    var pane: Pane; var isShown: Bool
    @State private var over = false
    var seen: some View {
        Button { Panes.shared.close(pane) } label: {
            Image(systemName: "xmark").font(.system(size: 9.5, weight: .bold)).foregroundStyle(over ? .white : .primary.opacity(0.7)).frame(width: 20, height: 20)
                .background(over ? Color(hex: 0xD9453D) : .primary.opacity(0.1), in: Circle())
        }
        .buttonStyle(.plain).onHover { over = $0 }.opacity(isShown && Panes.shared.now.canMove ? 1 : 0).allowsHitTesting(isShown && Panes.shared.now.canMove)
        .help(tr("Đóng cửa sổ", "Close window")).accessibilityLabel(tr("Đóng cửa sổ", "Close window"))
    }
}
