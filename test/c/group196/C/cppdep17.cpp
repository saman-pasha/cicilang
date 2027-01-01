// a deprecated namespace's function defined out of it, a deprecated member that an implicit destructor destroys, and a base's
// injected name (1.6.196)
namespace [[deprecated("old ns")]] on { int fn(); struct T { int g(); }; }
int on::fn() { return 2; }
int on::T::g() { return 3; }
struct M { M(); ~M(); int k; };
struct Q { Q(); M v [[deprecated]]; };
struct [[deprecated("b")]] Base { int x; };
struct Der : Base { Base *next; int g(const Base &b) { Base c = b; return c.x + x; } };
int main() { return on::fn() - 2; }
