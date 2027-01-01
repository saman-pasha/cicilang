// what a library object's elements keep: valid programs, each form on its own line
#include <cstdio>
#include <vector>
#include <list>
#include <stack>
#include <deque>
#include <memory>
static int stk() { std::stack<int> st; st.push(1); int &a = st.top(); st.push(2); st.pop(); return a + st.top(); }
static int lst() { std::list<int> l{1}; int &a = l.back(); l.push_back(2); l.pop_back(); auto it = l.begin(); l.push_front(4); return a + *it; }
static int dq() { std::deque<int> d{1}; int &a = d.front(); d.push_back(2); d.push_front(3); return a; }
static int moved() { int *s, *t; std::vector<std::unique_ptr<int>> vs; { auto q = std::make_unique<int>(42); s = q.get(); vs.push_back(std::move(q)); } std::vector<int> w; { std::vector<int> v{7}; t = &v[0]; w = std::move(v); } return *s + *t; }
static int released() { auto u = std::make_unique<int>(3); int *r = u.get(); int *o = u.release(); u.reset(new int(5)); int x = *r + *u; delete o; return x; }
static int swapped() { std::vector<int> a{1}, b{2}; int *p = &a[0]; a.swap(b); a.clear(); int *q = &b[0]; std::swap(a, b); b.clear(); return *p + *q; }
int main() { std::printf("%d\n", stk()); std::printf("%d\n", lst()); std::printf("%d\n", dq()); std::printf("%d\n", moved()); std::printf("%d\n", released()); std::printf("%d\n", swapped()); return 0; }
