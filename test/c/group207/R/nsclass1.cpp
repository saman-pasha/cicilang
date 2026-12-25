// A path that names a namespace names no class of its name, and one that names a class that is declared alone is refused.
namespace n { struct n; int g(int p) { return p; } }
struct Q; int a = Q::z; int b = n::n::z; int c = n::g(1);
