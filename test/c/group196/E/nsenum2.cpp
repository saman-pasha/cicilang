// deeper
extern "C" int printf(const char *, ...);
struct n { enum { t = 11 }; enum class m { t = 5, u = 6 }; };
namespace a { enum class b { v = 1 }; } namespace c { namespace b { enum { v = 21 }; int w = 22; } }
enum class b { v = 31 };
int main() { using namespace c; printf("%d %d %d %d %d %d\n", (int) n::m::t, n::t, (int) a::b::v, c::b::v, c::b::w, (int) ::b::v); }
