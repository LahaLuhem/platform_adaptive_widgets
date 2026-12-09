/// Where a text field's label sits.
enum PlatformLabelPosition() {
  /// In the field: Material floats it, Cupertino shows it as the placeholder unless there's a hint.
  inside,

  /// Outside the field, which then shows only its hint: above it on Material, as M3's
  /// [adjacent label](https://m3.material.io/components/text-fields/guidelines#a2c6b301-66b1-412f-991a-bf9b7ad0a012),
  /// and before it on Cupertino, as SwiftUI's
  /// [`LabeledContent`](https://developer.apple.com/documentation/swiftui/labeledcontent).
  outside,
}
