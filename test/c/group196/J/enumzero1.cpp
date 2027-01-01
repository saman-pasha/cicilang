// an enumeration's empty braces
enum class Fl : unsigned { None = 0, R = 1, W = 2 }; constexpr Fl operator|(Fl a, Fl b) { return static_cast<Fl>(static_cast<unsigned>(a) | static_cast<unsigned>(b)); } int f() { Fl f = Fl::R | Fl::W; f = f | Fl::R; f = Fl::R | Fl::W; return 0; } Fl &operator|=(Fl &a, Fl b) { return a = a | b; } void g(Fl f) { f |= Fl::R; }
