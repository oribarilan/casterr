import Foundation

extension String {
    /// True when the first letter is Hebrew or Arabic, so a title lines up on the right.
    public var startsRightToLeft: Bool {
        unicodeScalars.first { CharacterSet.letters.contains($0) }?.isRightToLeft ?? false
    }

    /// True when most of the first letters are Hebrew or Arabic, so Hebrew notes that start with an English name still
    /// line up on the right.
    public var isMostlyRightToLeft: Bool {
        let letters = unicodeScalars.lazy.filter { CharacterSet.letters.contains($0) }.prefix(200)
        let rightToLeft = letters.count { $0.isRightToLeft }
        return rightToLeft > 0 && rightToLeft * 2 >= letters.count
    }
}

extension Unicode.Scalar {
    /// Hebrew and Arabic letters, with their presentation forms.
    fileprivate var isRightToLeft: Bool {
        (0x0590...0x08FF).contains(value) || (0xFB1D...0xFDFF).contains(value) || (0xFE70...0xFEFF).contains(value)
    }
}
