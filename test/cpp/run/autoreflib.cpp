#include <stdio.h>
#include <utility>
#include <vector>
#include <string>
#include <map>
struct P { int a; int b; };
int main() {
    const std::pair<int, int> cpr(50, 51);
    auto &pf = cpr.first; auto &[p1, p2] = cpr;
    std::pair<int, int> npr(60, 61);
    auto &[p3, p4] = npr; p3 = 62;
    const std::vector<int> cv = {70, 71};
    auto &v0 = cv[0]; auto &vb = cv.back();
    std::vector<P> vp = {{80, 81}};
    auto &[v1, v2] = vp[0]; v1 = 82; auto &[v3, v4] = vp.front(); auto &[v5, v6] = *vp.begin();
    const std::string cs = "xy";
    auto &ch = cs[1];
    std::map<int, int> mp = {{1, 90}};
    auto &[mk, mv] = *mp.begin(); mv = 91;
    printf("%d %d %d %d %d %d %d %d %d %d %c %d\n", pf, p1 + p2, npr.first, v0, vb, vp[0].a, v3, v4, v5, v6, ch, mp[1]);
    return 0;
}
