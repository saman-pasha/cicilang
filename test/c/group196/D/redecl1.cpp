// C++'s names declared twice in a file and in a namespace: enumerators, typedefs, aliases, templates, a namespace's name (1.6.196)
enum E3 { A, A };
enum { B }; enum { B, B9 };
int C; enum { C, C9 };
typedef int T1; typedef long T1;
typedef int T3; typedef int T3;
typedef int T4; struct T4 { };
struct T2 { }; typedef struct T2 T2;
namespace n { enum { A, A2, A2 }; typedef int T; typedef long T; }
namespace n { typedef int T; int A3; }
namespace o { } int o;
int p; namespace p { }
template <class T> struct V { }; template <class T> struct V { };
template <class T> void t(T) { } template <class T> void t(T) { }
template <class T, class T> struct V2 { };
using U = int; using U = long;
int last() { return zz; }
