#include <bitset>
#include <tuple>
constexpr std::tuple<int, double, char> t{1, 2.5, 'c'}; static_assert(std::get<0>(t) == 1);
constexpr int bits() { std::bitset<8> b; b.set(2); b.flip(3); return (int)b.count(); } static_assert(bits() == 2);
int main() { return 0; }
