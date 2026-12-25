struct Z { const int q; int w; int s() const { return q + w; } };
struct E : Z { E(int a) : Z{a, 8} { this->q = 5; q = 6; } };
struct F { const int c; Z z; F() : c(1), z{1, 2} { c = 3; this->c = 4; z.q = 5; } ~F() { c = 5; } };
int main() { return 0; }
