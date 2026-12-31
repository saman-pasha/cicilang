#include <iostream>
#include <string>
struct In { operator int() const { return 5; } }; std::ostream &operator<<(std::ostream &o, In) { return o << "in"; }
struct Ks { std::string s; int n; bool operator==(const Ks &) const = default; };
template <> struct std::hash<Ks> { size_t operator()(const Ks &k) const { string t = k.s; return hash<string>()(t) ^ hash<int>()(k.n); } };
int main() { In i; std::cout << i << ' ' << (std::hash<Ks>()(Ks{"a", 1}) == std::hash<Ks>{}(Ks{"a", 1})) << '\n'; }
