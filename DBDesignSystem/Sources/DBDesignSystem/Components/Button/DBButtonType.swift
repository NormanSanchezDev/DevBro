public enum DBButtonType: String, CaseIterable, Identifiable {
    case primary
    case secondary
    case tertiary
    case disabled

    public var id: Self { self }
}
