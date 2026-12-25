// CONSTEVAL AND CONSTINIT AT C++17 (1.6.219)
constinit int k = 5;
static constinit int k2 = 5;
struct S { static consteval int f() { return 1; } consteval int g(); };
int main() { return k; }
