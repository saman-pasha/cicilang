// global paths to an inline namespace's names
#include <cstdlib>
namespace n { int abs(int x) { return 3; } inline namespace i { int f(int x) { return 4; } } } inline namespace j { int q(int x) { return 5; } }
int main() { return ::abs(-1) + n::abs(1) + n::f(1) + ::q(1) - 13; }
