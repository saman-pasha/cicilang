// what a library object's elements keep: valid programs, each form on its own line
#include <cstdio>
#include <vector>
#include <list>
#include <map>
#include <set>
#include <queue>
static int reserved() { std::vector<int> v; v.reserve(8); v.push_back(1); int *p = &v[0]; int &r = v.back(); for (int i = 0; i < 5; i++) v.push_back(i); return *p + r; }
static int again() { std::vector<int> v{1, 2}; int s = 0; for (int i = 0; i < 5; i++) { v.push_back(i); int *p = &v[0]; int &r = v.back(); s += *p + r; } return s; }
static int erases() { std::list<int> l{1, 2, 3, 4, 5}; for (auto it = l.begin(); it != l.end();) { if (*it % 2) it = l.erase(it); else ++it; } int s = 0; for (int x : l) s += x; return s; }
static int mapit() { std::map<int, int> m{{1, 2}, {3, 4}, {5, 6}}; for (auto it = m.begin(); it != m.end();) { if (it->first == 3) m.erase(it++); else ++it; } int s = 0; for (auto &[k, v] : m) s += k * v; auto f = m.find(5); int *q = &f->second; auto g = m.find(1); m.erase(g); return s + *q + f->second; }
static int brk() { std::set<int> st{1, 2, 3}; for (auto it = st.begin(); it != st.end(); ++it) if (*it == 2) { st.erase(it); break; } return (int)st.size(); }
static int que() { std::queue<int> q; q.push(1); q.push(2); int &a = q.front(); int s = a; q.pop(); int &b = q.front(); q.push(3); s += b * 10; q.pop(); return s + q.front() * 100; }
int main() { std::printf("%d\n", reserved()); std::printf("%d\n", again()); std::printf("%d\n", erases()); std::printf("%d\n", mapit()); std::printf("%d\n", brk()); std::printf("%d\n", que()); return 0; }
