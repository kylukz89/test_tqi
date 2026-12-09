import SwiftUI

struct SearchBarView: View {
    @Binding var text: String
    let placeholder: String

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(.secondary)

            TextField(placeholder, text: $text)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .submitLabel(.search)

            if !text.isEmpty {
                Button {
                    text = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(Color.secondary)
                }
                .accessibilityLabel(AppStrings.Characters.clearSearch)
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 11)
        .background(DesignTokens.secondaryBackground)
        .clipShape(RoundedRectangle(cornerRadius: 13))
        .padding(.horizontal)
        .padding(.vertical, 8)
    }
}

struct CharacterImageView: View {
    let url: URL?
    let width: CGFloat?
    let height: CGFloat
    let cornerRadius: CGFloat

    var body: some View {
        AsyncImage(url: url) { phase in
            switch phase {
            case let .success(image):
                image.resizable().scaledToFill()
            case .empty:
                ProgressView()
                    .accessibilityLabel(AppStrings.Characters.loading)
            case .failure:
                Image(systemName: "person.crop.circle.badge.exclamationmark")
                    .resizable()
                    .scaledToFit()
                    .padding(14)
                    .accessibilityLabel(AppStrings.Errors.somethingWentWrong)
            @unknown default:
                Color.gray.opacity(0.2)
            }
        }
        .frame(width: width, height: height)
        .background(Color.gray.opacity(0.15))
        .clipShape(RoundedRectangle(cornerRadius: cornerRadius))
    }
}

struct FavoriteButton: View {
    let isFavorite: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: isFavorite ? "star.fill" : "star")
                .font(.title2)
                .foregroundStyle(isFavorite ? .yellow : DesignTokens.accent)
        }
        .accessibilityLabel(
            isFavorite ? AppStrings.Characters.removeFavorite : AppStrings.Characters.addFavorite
        )
    }
}

struct CharacterDetailFieldsView: View {
    let character: Character

    var body: some View {
        VStack(spacing: 0) {
            CharacterDetailRow(title: AppStrings.Details.status, value: character.status)
            CharacterDetailRow(title: AppStrings.Details.species, value: character.species)
            CharacterDetailRow(title: AppStrings.Details.gender, value: character.gender)
            CharacterDetailRow(title: AppStrings.Details.origin, value: character.origin)
            CharacterDetailRow(
                title: AppStrings.Details.lastKnownLocation,
                value: character.location
            )
        }
        .background(DesignTokens.secondaryBackground)
        .clipShape(RoundedRectangle(cornerRadius: DesignTokens.cardCornerRadius))
    }
}

struct CharacterDetailRow: View {
    let title: String
    let value: String

    var body: some View {
        HStack(alignment: .top) {
            Text(title)
                .foregroundStyle(.secondary)
            Spacer(minLength: 16)
            Text(value.isEmpty ? AppStrings.Details.unknown : value)
                .multilineTextAlignment(.trailing)
        }
        .padding()
        .overlay(alignment: .bottom) { Divider() }
    }
}

