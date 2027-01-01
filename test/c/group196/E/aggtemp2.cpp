#include <cstdio>
#include <vector>
#include <memory>
#include <map>
#include <optional>
struct Q { int id; ~Q() { std::printf("~%d ", id); id = -1; } }; struct S { Q q; int n; }; struct H { Q a; Q b; H(int k) : a(Q{k}), b{k + 1} {} }; struct D : Q { int z; };
Q mk(int k) { return Q{k}; } Q mk2(int k) { if (k) return {k}; return Q{}; } S mks() { return S{Q{1}, 2}; } int ta(Q a, const Q &b, Q &&c) { return a.id + b.id + c.id; }
Q G = Q{40}; static S GS{Q{41}, 1}; Q GA[2] = {Q{42}, {43}}; struct M { Q q = Q{9}; Q r{8}; int k = Q{7}.id; }; template <class T> T gen(int k) { return T{k}; } template <class T> int use(T t) { return T{3}.id + t.id; }
int thr(int k) { try { if (k) throw Q{k}; } catch (const Q &q) { return q.id; } return 0; }
int dflt(Q q = Q{6}, const Q &r = {5}) { return q.id + r.id; }
int main() {
  Q a = Q{1}; Q b{2}; auto c = Q{3}; Q d = mk(4); const Q &e = Q{5}; Q &&f = Q{6}; std::printf("|\n"); S s = mks(); S s2{Q{7}, 8}; H h(10); std::printf("%d %d|\n", s.q.id, h.b.id);
  Q arr[2] = {Q{11}, mk(12)}; Q *p = new Q{13}; delete p; Q *q = new Q(Q{14}); delete q; std::printf("|\n"); std::printf("%d|\n", ta(Q{15}, Q{16}, Q{17})); std::printf("%d %d|\n", thr(3), thr(0));
  M m; std::printf("%d %d|\n", m.q.id, m.k); std::printf("%d %d|\n", gen<Q>(18).id, use(Q{19})); std::printf("%d|\n", dflt()); std::printf("%d|\n", dflt(Q{20})); D dd{{21}, 3}; std::printf("%d %d|\n", D{{22}, 4}.z, dd.id);
  std::vector<Q> v; v.reserve(4); v.push_back(Q{23}); v.emplace_back(Q{24}); std::printf("%d|\n", v[1].id); auto u = std::make_unique<Q>(Q{25}); std::printf("%d|\n", u->id); std::map<int, Q> mp; mp.emplace(1, Q{26}); mp.insert({2, Q{27}}); std::printf("%d|\n", mp.at(2).id); std::optional<Q> o = Q{28}; std::printf("%d|\n", o->id);
  static Q st = Q{29}; auto l = [x = Q{30}](Q y) { return x.id + y.id; }; std::printf("%d|\n", l(Q{31})); for (int i = 0; i < 2 + 0 * Q{i}.id; i++) std::printf("i%d ", i); while (Q{32}.id == 0) ; if (Q z = Q{33}; z.id) std::printf("%d|\n", z.id); switch (Q{34}.id) { case 34: std::printf("s|\n"); }
  a = Q{35}; std::printf("|\n"); b = mk(36); std::printf("%d|\n", a.id > 0 ? Q{37}.id : mk(38).id); Q t = c.id ? Q{39} : mk(1); auto lm = [] { return Q{44}; }; lm(); std::printf("%d %d|\n", lm().id, sizeof(Q{45}) == 4); (void)st;
}
