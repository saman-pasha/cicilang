#define STR(x) #x
#define P(x) _Pragma(STR(x))
P(message("hi"))
_Pragma(STR(pack(1)))
int x;
#define Q _Pragma
Q("pack(2)") int y;
#define B _Pragma(3)
int z;
_Pragma
("pack(4)")
int w;
