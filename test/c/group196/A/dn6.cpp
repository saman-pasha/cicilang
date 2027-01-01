// ... in a class and at the file scope
struct K { enum { d = 1 }; enum { d = 2 }; };
struct L { int g; enum { g = 1 }; };
struct M { enum { g = 1 };
  int g; int h(); };
struct N { typedef int t; typedef int t; typedef int v; typedef long v; };
class O { struct s { int a; }; struct s { int b; }; void m() { enum { z }; enum { z }; } };
struct Q { int h(void); enum { h }; };
enum { d = 1 }; enum { d = 2 };
enum e { A }; enum f { B, A };
typedef int t; typedef long t;
namespace n { enum { X }; } namespace n { enum { X }; int y; }
namespace n { typedef int y; int X(); }
enum class ec { p, p };
