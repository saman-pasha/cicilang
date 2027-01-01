// a tag defined again under another key ([dcl.type.elab]/3), and an enumeration of the other scope ([dcl.enum]/5)
enum e { A }; enum class e { B }; enum class f { C }; enum f { D };
struct a { int b; };
union a { int c; };
class g { int b; };
struct g { int c; };
enum h { X };
struct h { int c; };
enum i { Y };
enum i { Z };
enum class j { X };
enum class j { Y };
namespace n { struct a { int b; }; }
namespace n { union a { int b; }; }
enum k : int; enum class k { B };
int main() { return 0; }
