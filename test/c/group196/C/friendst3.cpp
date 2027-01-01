#include <cstdio>
#include <string>
#include <algorithm>
struct Item { std::string name; int qty; bool operator<(const Item &o) const { return name < o.name; } };
int main() { Item v[] = { { "saw", 2 }, { "axe", 1 }, { "nail", 3 } }; std::sort(v, v + 3); printf("%s %s %s\n", v[0].name.c_str(), v[1].name.c_str(), v[2].name.c_str()); }
