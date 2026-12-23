#include <cstdio>
#include <cstdlib>
static void work(int c) { if (c > 1) throw c; std::printf("w\n"); }
static void die(int c) {
    try { work(c); std::exit(3); }
    catch (int e) { std::printf("e %d\n", e); std::exit(4); }
    catch (...) { throw; }
}
static void loop(int n) { again: if (n-- == 0) std::exit(5); goto again; }
struct D { int k; void stop() const { std::exit(k); } [[noreturn]] static void quit() { std::exit(9); } };
static void (*const bye)(int) = std::exit;
static int f(int which) {
    char *p = static_cast<char *>(std::malloc(4)); if (!p) return 1;
    p[0] = 'a'; std::printf("%c\n", p[0]);
    if (which == 1) { std::free(p); die(1); }
    if (which == 2) { std::free(p); die(2); }
    if (which == 3) { std::free(p); loop(4); }
    if (which == 4) { D d{6}; std::free(p); d.stop(); }
    if (which == 5) { std::free(p); bye(7); }
    std::free(p); return 0;
}
int main(int argc, char **) { std::atexit([] { std::fflush(stdout); std::_Exit(0); }); return f(argc + 1); }   // the exit's status is 0 for the .expect
