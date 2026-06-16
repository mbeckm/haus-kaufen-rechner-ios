import SwiftUI

struct AppView: View {
    var body: some View {
        GuidedInputView()
            .tint(AppTheme.accent)
    }
}

#Preview {
    AppView()
}

