// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at http://mozilla.org/MPL/2.0/

import Account
import SwiftUI

/// A collapsible card in the drawer that shows one account and its folders.
///
/// The label shows the account's avatar, name, and (when the name isn't itself an email address) its first identity's
/// address. Expanding the card lists the account's folders as `MailboxDropdownRowView`s. While collapsed, the label
/// shows the total unread count for the account.
///
/// The account comes from the `FolderManager` in the environment, so callers must inject one for the account to show.
///
/// The collapsed unread count is the folder manager's `unreadCount`: every folder's unread emails, subfolders
/// included. A folder with a `nil` `unreadEmails` counts as zero.
///
/// - Parameter select: Called with the mailbox of any folder row that's tapped; the mailbox belongs to this card's
///   account.
struct AccountFolderDisclosureView: View {
    @Environment(FolderManager.self) private var folderManager: FolderManager
    @State private var isExpanded: Bool = false
    var select: (Mailbox) -> Void

    var body: some View {
        DisclosureGroup(isExpanded: $isExpanded) {
            ForEach(folderManager.folders) { folder in
                MailboxDropdownRowView(folder: folder, select: select)
            }
            .padding(.vertical, 10)
        } label: {
            HStack {
                AvatarView(
                    displayName: folderManager.account.drawerTitle,
                    bubbleColor: Color(folderManager.account.avatarColor)
                )
                VStack(alignment: .leading) {
                    Text(folderManager.account.drawerTitle)
                        .font(.body)
                        .truncationMode(.middle)
                    if !folderManager.account.drawerTitle.isEmailAddress,
                        let email = folderManager.account.identities.first?.email, !email.isEmpty
                    {
                        Text(email)
                            .font(.caption2)
                            .truncationMode(.middle)
                    }
                }.padding(.horizontal)
                    .foregroundStyle(.black)
                Spacer()
                if (!isExpanded && folderManager.unreadCount > 0) {
                    UnreadCounter(unreadCount: folderManager.unreadCount, hasNew: false)
                }
            }.padding(.vertical, 10)
                .safeAreaPadding(.horizontal)
        }.padding(.horizontal, 10)
            .background {
                RoundedRectangle(cornerRadius: 24)
                    .foregroundStyle(.white)
            }
    }
}

#Preview {
    @Previewable @State var mailboxes: FolderManager = FolderManager(account: Account("temp@email.com"))

    AccountFolderDisclosureView { _ in }
        .environment(mailboxes)
}

private extension Account {
    /// Prefer display name; fall back to email when name is empty.
    var drawerTitle: String {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        if !trimmed.isEmpty { return trimmed }
        if let value = emailAddress?.value, !value.isEmpty { return value }
        if let value = identities.first?.value, !value.isEmpty { return value }
        return "Account"
    }
}
