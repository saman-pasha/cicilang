constexpr int four() { return 4; }
struct P { enum { t = four(), u = 8 / (t - 4) } e; int k; };
struct P2 { int k; enum E3 { t3 = four(), u3 = 8 / (t3 - 4) } e; } p2;
union P4 { int k; enum E3 { t3 = four(), u3 = 8 / (t3 - 4) } e; };
typedef struct { int k; enum E3 { t3 = four(), u3 = 8 / (t3 - 4) } e; } P5;
int main() { struct L { int k; enum E3 { t3 = four(), u3 = 8 / (t3 - 4) } e; }; return 0; }
