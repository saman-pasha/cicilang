struct Z { const int q; };
struct K6 { Z z{1}; Z y; K6(int) : y{2} {} };
struct K7 : Z { K7(int) : Z{3} {} };
int main() { K6 a(1); K7 b(1); return a.z.q + a.y.q + b.q - 6; }
