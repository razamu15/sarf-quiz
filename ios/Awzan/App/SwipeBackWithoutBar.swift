// The edge swipe back, kept on a pushed page that hides the system bar.

import UIKit

// CHOICE: a page that hides the system bar to draw its own back chevron, as Stats
// does, loses the edge swipe back, because the bar's back button owns it. Every
// navigation controller lets the swipe start whenever there is a page to go back
// to, so a hidden bar changes nothing; at a stack's root there is none, and the
// tab pager keeps the swipe.
/// Lets the edge swipe back start on any pushed page, bar or no bar.
///
///     Home › Stats (no bar)     the edge swipe goes back to Home
///     Home (root)               the swipe is left to the tab pager
///
/// Used by: every navigation stack in the app, Home's and More's; it matters only
/// for the Stats | History page, the one pushed page with its bar hidden.
extension UINavigationController: @retroactive UIGestureRecognizerDelegate {
    override open func viewDidLoad() {
        super.viewDidLoad()
        interactivePopGestureRecognizer?.delegate = self
    }

    /// Only while a page is pushed: a swipe at the root would start a pop with nothing under it.
    public func gestureRecognizerShouldBegin(_ gestureRecognizer: UIGestureRecognizer) -> Bool {
        guard gestureRecognizer === interactivePopGestureRecognizer else { return true }
        return viewControllers.count > 1
    }
}
