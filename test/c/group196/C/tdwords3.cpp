// 1.6.214: a static data member of an unnamed struct that a typedef names, and of a local class in a template, said once
typedef struct { static const int x = 4; int y; } TD; typedef union { static int s; int w; } TU; namespace n { typedef struct { static int q; } NT; }
template <class T> int tl() { struct loc { static int t; T u; }; return 0; }
struct OK { static int s; }; int OK::s = 3;
int main() { struct q { static int t; int u; }; return tl<int>() + OK::s; }
