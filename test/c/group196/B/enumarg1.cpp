// a const object of a scoped enumeration for a parameter by value (1.6.214)
enum class Mode : unsigned char { on = 1, off };
constexpr Mode dm = Mode::on; const Mode dn = Mode::on;
int sw(Mode m) { return m == Mode::on; }
int main() { const Mode l = Mode::off; return sw(dm) + sw(dn) + sw(l) - 2; }
