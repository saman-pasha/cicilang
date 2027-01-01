// WHAT NEEDS NO DEFAULT MEMBER INITIALIZER BEFORE THE CLASS IS COMPLETE (1.6.214): a body, a constructor's list, a member's own default, a use after the class, a
// constructor that the program wrote, a class template's instance, every member given, a pointer, a size and a class that is not nested
extern "C" int printf(const char *, ...);
struct Out { int size = 7; bool on = true; };
class Server {
public:
  struct Options { int port = 80; const char *host = "local"; struct Limits { int max = 10; double rate = 1.5; } limits; };
  struct Written { int k; Written(int a = 6) : k(a) {} };
  Server() : opts_(), own_(Options{}.port) { Options o; Options p{}; Options q = {}; own_ += o.port + p.port + q.limits.max; }
  explicit Server(const Options &o) : opts_(o), own_(0) {}
  Server(int port, Written w = Written(), Out x = Out(), Out y = {}, Options *z = nullptr, unsigned long s = sizeof(Options)) : own_(port + w.k + x.size + y.size + (z ? 1 : 0) + (s > 0)) { opts_.port = port; }
  static Options defaults() { Options o; o.limits.max = 20; return o; }
  Options make(Options o) const { o.port++; return o; }
  int total(Written w = {}, Written v = Written(2), int e = Options::Limits{ 3, 2.5 }.max) const { return w.k * 100 + v.k * 10 + e; }
  int port() const { return opts_.port; } int mine() const { return own_; } double rate() const { return opts_.limits.rate + Options().limits.rate; }
  Options opts_ = Options(); Options::Limits lim_ = {}; int first_ = Options{}.limits.max + Options().port;
private:
  int own_;
};
template <class T> struct Box { struct Cfg { T low = 1; T high = 9; }; Cfg c; Box(Cfg k = Cfg()) : c(k) {} static T top(Cfg k = {}) { return k.high; } T span(int d = sizeof(Cfg)) { return c.high - c.low + d - d; } };
struct Cp { struct M { int a = 1; int b = 2; }; static M mk() { return M{ 5 }; } int f(M x = { mk() }) { return x.a * 10 + x.b; } };
namespace n { struct Log { enum Level { info, warn }; struct Sink { Level at = warn; int seen = 0; }; Sink s; void add(Level l) { Sink t; if (l >= t.at) s.seen++; } }; }
int f(Server::Options o = Server::Options(), Server::Options p = {}) { return o.port + p.limits.max; }
int main() {
  Server a; Server b(Server::Options{ 81, "h", { 4, 0.5 } }); Server c(82); Server::Options d; d.port = 90; Server e(d);
  printf("%d %d %d %d %d %d %d\n", a.port(), a.mine(), b.port(), b.opts_.limits.max, c.port(), c.mine(), e.port());
  printf("%d %d %d %g %d %d\n", Server::defaults().limits.max, a.make({}).port, a.total(), a.rate(), a.lim_.max, a.first_);
  Box<int> x; Box<double> y; Box<int> z({ 3, 4 }); printf("%d %g %d %d %g\n", x.span(), y.span(), z.span(), Box<int>::top(), Box<double>::top());
  n::Log l; l.add(n::Log::info); l.add(n::Log::warn); printf("%d %d %d %d\n", l.s.seen, f(), f({ 1 }), Cp().f());
  struct L { struct N { int v = 4; N(int k) : v(k) {} N() {} }; int g(N x = N(), N y = 3) { return x.v * 10 + y.v; } N m = N(8); int k = N().v; }; L q; printf("%d %d %d\n", q.g(), q.m.v, q.k);
  return 0;
}
