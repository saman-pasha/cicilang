// a static data member's initializer in its class: not const, floating, of a literal type (1.6.214)
namespace a0 {
struct S { static int a = 1; 
 static int b[2] = {1, 2}; 
 static const char *p = "a"; 
 static int *const q = 0; 
 static char *r{nullptr}; };
}
namespace a1 {
struct S { static const double d = 1.5; 
 static const int k = 3; 
 static const bool b = true; 
 static const float f{2}; 
 static constexpr double e = 2; };
}
namespace a2 {
struct T { int a; }; struct S { static const T t = {1}; 
 static T u = {1}; 
 static T v; 
 static const int c[2] = {1, 2}; };
}
namespace a3 {
template <class T> struct S { static int a = 1; 
 static T b = 2; 
 static T *p = 0; 
 static const T k = 3; };
S<int> s;
}
