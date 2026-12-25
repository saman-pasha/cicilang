// a class template's member type is no name that clang corrects (1.6.214)
template <class T_1> struct Holder { struct Inner { }; typedef int Itype; static int stat1; };
Inner a_1;
Itype b_1;
void fdd() { Inner c_1; int d_1 = stat1; }
template <class T_2> struct Holdera { struct Innera { }; };
namespace ns { template <class T_2> struct Keeper { struct Within { }; }; struct Plain { struct Deeper { }; }; }
Within a_2;
Deeper b_2;
