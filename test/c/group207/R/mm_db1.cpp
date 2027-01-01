#include <cstdio>
template <class T> T tf(T v) noexcept(sizeof(T) == 4);
template <class T, int N> int tg(T (&a)[N]) noexcept(N > 2);
template <class T> T th(T v) noexcept(sizeof(T) == 4) { return v; }
template <class T> T ti(T v); template <class T> T tj(T v) noexcept;
int main() { int a[2], b[3]; printf("%d %d %d %d %d %d %d %d\n", noexcept(tf(1)), noexcept(tf('a')), noexcept(tg(a)), noexcept(tg(b)), noexcept(th(1)), noexcept(th('a')), noexcept(ti(1)), noexcept(tj(1))); printf("%d %d %d %d\n", noexcept(tf<int>('a')), noexcept(tf<char>(1)), noexcept(th<int>('a')), noexcept(th<char>(1)));
  static_assert(!noexcept(tf('a')) && noexcept(tf<int>('a'))); }
