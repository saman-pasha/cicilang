#include <utility>
struct K { static constexpr std::pair<int, char> pr{3, (char)99}; static constexpr int f = pr.first; }; static_assert(K::f == 3 && K::pr.second == 99);
