// what a library object's elements keep: valid programs, each form on its own line
#include <cstdio>
#include <vector>
#include <algorithm>
static int param(std::vector<int> &v) { int &r = v[0]; v.push_back(9); return r; }
static int finds() { std::vector<int> v{3, 1, 2}; std::sort(v.begin(), v.end()); auto it = std::find(v.begin(), v.end(), 2); int k = (int)(it - v.begin()); v.erase(it); v.insert(v.begin(), 8); return k + v[0] + (int)v.size(); }
static int idx() { std::vector<int> v{1}; const int &r = v[0]; int c = r; v.clear(); v.push_back(4); const int &r2 = v[0]; return c + r2; }
int main() { std::vector<int> v{5}; v.reserve(100); std::printf("%d\n", param(v)); std::printf("%d\n", finds()); std::printf("%d\n", idx()); return 0; }
