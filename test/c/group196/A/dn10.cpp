// an enumeration defined again declares no enumerator (1.6.203)
enum e { A, B }; enum e { A, C };
namespace n { enum f { X }; enum f { X }; }
struct s { enum g { Y }; enum g { Y }; };
void h() { enum k { Z }; enum k { Z }; }
typedef int ta; using ta = long;
struct sa { typedef int tb; using tb = char; };
void ha() { typedef int tc; using tc = short; }
using td = int; using td = long;
namespace n { using te = int; using te = long; }
void hb() { using tf = int; using tf = short; }
