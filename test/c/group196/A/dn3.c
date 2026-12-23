/* C's file scope: an enumerator after another kind, and those of the members (1.6.201) */
int g; enum { g = 1 };
typedef int t; enum { t };
int h(void); enum { h };
struct s { enum { A } m; int k; }; enum { A };
struct r { enum { B } m;
  enum { B } n; };
enum { C,
  C };
