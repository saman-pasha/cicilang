constexpr double dz(double x) { return 1.0 / x; }
static_assert(dz(0.0) > 0);
constexpr double q = dz(0.0);
constexpr float qf = 1.0f / 0.0f;
constexpr double k2(double x, int n) { return (x - 1) / n; }
static_assert(k2(1, 0) > 0);
constexpr double z3() { return 1.0 / 0; }
double run = 1.0 / 0.0;
int main() { return 0; }
