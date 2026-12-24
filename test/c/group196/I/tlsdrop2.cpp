// a thread's objects that own in C++: a namespace's, a class's static, a block's, a lambda's, a template's and an inline function's (1.6.214)
#include <vector.pl>
#include <string.pl>
#include <stdio.h>
#include <pthread.h>
namespace n { thread_local vector<int> v = [int; 1, 2]; static thread_local string s = "abc"; int add(int x) { push(v, x); append(s, "d"); return (int)(len(v) + len(s)); } }
struct S { static thread_local vector<int> v; vector<int> own_; int go() { push(v, 1); push(own_, 2); return (int)(len(v) + len(own_)); } };
thread_local vector<int> S::v;
int f(int x) { thread_local vector<int> w = [int; 1, 2, 3]; push(w, x); auto g = [](int y) { static thread_local vector<int> q; push(q, y); return (int)len(q); }; g(1); return (int)len(w) + g(2); }
template <class T> T t(T x) { thread_local vector<T> w[2]; push(w[1], x); return (T)len(w[1]); }
inline int h(int x) { thread_local vector<int> w; push(w, x); return (int)len(w); }
static void *th(void *) { S s; s.go(); n::add(2); f(1); t(1); t(1.5); h(1); printf("%d %d %d %d %.0f %d\n", s.go(), n::add(1), f(2), t(2), t(2.5), h(2)); push(n::v, 4); return 0; }
int main() { pthread_t a, b; pthread_create(&a, 0, th, 0); pthread_join(a, 0); pthread_create(&b, 0, th, 0); pthread_join(b, 0); S s; f(1); printf("%d %d %d %d %d\n", s.go(), n::add(1), f(1), t(1), h(4)); return 0; }
