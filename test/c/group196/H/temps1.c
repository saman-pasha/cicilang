/* temporaries of a type that has a drop: thrown away, a member read, handed by address, indexed, in conditions, calls, a loop */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <vector.pl>
#include <string.pl>
#include "../../run/autodrop.pl"
struct tk { track<int> t; int a[2]; };
static track<int> make(const char *s, int n) { track<int> t = tracked<int>(s, n); return t; }
static struct tk tkm(const char *s, int n) { struct tk k = { make(s, n), { n, n + 1 } }; return k; }
static vector<int> vec(int n) { vector<int> v; for (int i = 0; i < n; i++) push(v, i * 10); return v; }
static string str(const char *s) { string t = s; return t; }
static int show(const char *w, int n) { printf("%s %d\n", w, n); return n; }
static int ret(void) { return make("ret", 5).val + 1; }
int main(void) {
    make("thrown", 4); puts("after"); (void)make("void", 1); make("c1", 1), make("c2", 2);
    int v = make("mem", 7).val; show("v", v); show("two", make("x", 1).val + make("y", 2).val);
    show("arr", tkm("arr", 3).a[1]); show("deep", tkm("deep", 4).t.val); show("len", (int)len(vec(3))); show("idx", vec(3)[2]);
    if (make("cond", 1).val) puts("yes"); else puts("no"); int n = 0; while (make("loop", n).val < 2) n++;
    for (int i = 0; i < 1 && make("for", i).val == 0; i++) puts("body"); show("ret", ret()); show("ne", v == 7 || make("never", 1).val);
    show("tern", v ? 3 : make("not", 1).val); printf("%s\n", c_str(str("text"))); string s = "abc"; if (s == str("abc")) puts("eq"); printf("%s\n", c_str(s + str("def")));
    switch (make("sw", 2).val) { case 2: puts("two"); } puts("end"); return 0;
}
