#include <cstdio>
#include <cstdlib>
#include <exception>
#include <unistd.h>
#include <sys/wait.h>
static int lim = 0, made = 0; struct T { int id; T(int i) : id(i) {} T(const T &o) : id(o.id) { if (++made == lim) throw 5; } ~T() {} }; struct N { int k; N(int i) : k(i) {} N(const N &o) noexcept : k(o.k) {} };
static int in(void (*f)()) { std::fflush(stdout); int p = fork(); if (!p) { std::set_terminate([] { std::_Exit(77); }); made = 0; try { f(); } catch (int i) { std::_Exit(10 + i); } catch (...) { std::_Exit(9); } std::_Exit(0); } int s; waitpid(p, &s, 0); return WIFEXITED(s) ? WEXITSTATUS(s) : -1; }
void byval() { try { throw T(1); } catch (T t) { if (t.id != 1) std::_Exit(3); } } void byref() { try { throw T(1); } catch (const T &t) { T u(t); } } void nested() { try { try { throw T(2); } catch (T a) { throw; } } catch (T b) { } } void nx() { try { throw N(4); } catch (N n) { if (n.k != 4) std::_Exit(3); } }
void body() { try { throw T(1); } catch (T t) { throw 6; } } void both() { try { throw T(3); } catch (int) { } catch (T t) { T v = t; } }
int main() { void (*fs[])() = {byval, byref, nested, nx, body, both}; for (lim = 0; lim < 4; lim++) { for (auto f : fs) std::printf("%d ", in(f)); std::printf("\n"); } return 0; }
