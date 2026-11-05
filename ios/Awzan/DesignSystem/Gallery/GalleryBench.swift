// One family of components on the design-system gallery, under one title.

import SwiftUI

/// A family of components shown together, such as everything the Tables screen
/// uses. `AWZAN_GALLERY=<id>` shows it alone, so keep a bench about one screen
/// tall: a screenshot only shows what fits.
///
/// Used by: DesignSystemGallery, which lists every bench, and its Page, which
/// picks the ones to show.
struct GalleryBench: Identifiable {
    /// What `AWZAN_GALLERY` names to show only this bench: `tables-components`.
    let id: String
    let title: String
    let content: () -> AnyView

    init<Content: View>(id: String, title: String, @ViewBuilder content: @escaping () -> Content) {
        self.id = id
        self.title = title
        self.content = { AnyView(content()) }
    }
}
