// a namespace and another namespace's scoped enumeration of one name
extern "C" int printf(const char *, ...);
namespace m { enum class n { t = 5, z }; int in() { return (int) n::t; } namespace k { int in2() { return (int) n::z; } } } namespace n { enum { t = 11 }; namespace d { enum { t = 12 }; } int in() { return n::t + d::t; } }
int a[n::t]; int main() { printf("%d %d %d %d %d %d %d\n", (int) m::n::t, n::t, ::n::t, n::d::t, m::in(), m::k::in2(), n::in()); switch (11) { case n::t: printf("%d\n", (int) sizeof a); } using namespace m; }
