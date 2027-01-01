/* static locals of a type that has a drop: one, one given = {0}, an array, a struct that holds one, a vector; each dropped after main */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <vector.pl>
#include "../../run/autodrop.pl"
struct pair2 { track<int> a; int n; };
static track<int> gt;
static int count(void) { static track<int> t; if (!t.tag) t = tracked<int>("s", 1); return ++t.val; }
static int count0(void) { static track<int> t = {0}; if (!t.tag) t = tracked<int>("z", 1); return ++t.val; }
static int arr(int i) { static track<int> ts[2]; ts[i] = tracked<int>(i ? "b" : "a", i + 1); return ts[i].val; }
static int held(int i) { static struct pair2 p; p.a = tracked<int>(i ? "h1" : "h0", i); p.n++; return p.n + p.a.val; }
static int vec(int i) { static vector<int> v; push(v, i); return (int)len(v) + v[0]; }
int main(void) { gt = tracked<int>("g", 0); printf("%d %d\n", count(), count()); printf("%d\n", count0()); printf("%d %d\n", arr(0), arr(1)); printf("%d\n", arr(1)); printf("%d\n", held(0)); printf("%d\n", held(1)); printf("%d %d\n", vec(4), vec(5)); puts("end"); return 0; }
