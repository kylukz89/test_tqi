import SwiftUI

struct LaunchView: View {
    let container: AppContainer
    @StateObject private var viewModel = LaunchViewModel()

    var body: some View {
        Group {
            if viewModel.isShowingSplash {
                SplashView()
            } else {
                AppRootView(container: container)
            }
        }
        .task {
            viewModel.start()
        }
    }
}

struct SplashView: View {
    var body: some View {
        ZStack {
            Color.black
                .ignoresSafeArea()

            VStack(spacing: 20) {
                Image("SplashIcon")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 140, height: 140)
                    .clipShape(RoundedRectangle(cornerRadius: 30))
                    .shadow(color: DesignTokens.accent.opacity(0.65), radius: 22)

                Text(AppStrings.Navigation.appTitle)
                    .font(.largeTitle.bold())
                    .foregroundStyle(.white)

                ProgressView()
                    .tint(DesignTokens.accent)
            }
        }
        .accessibilityElement(children: .combine)
    }
}

@MainActor
final class LaunchViewModel: ObservableObject {
    @Published private(set) var isShowingSplash = true
    private var task: Task<Void, Never>?

    deinit {
        task?.cancel()
    }

    func start() {
        guard isShowingSplash, task == nil else { return }

        task = Task { [weak self] in
            do {
                try await Task.sleep(nanoseconds: 2_000_000_000)
                guard !Task.isCancelled else { return }
                self?.isShowingSplash = false
                self?.task = nil
            } catch {
                self?.isShowingSplash = false
                self?.task = nil
            }
        }
    }
}

