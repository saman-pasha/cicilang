#pragma once
#define DEP(m) __attribute__((deprecated(m)))
#define DEPR [[deprecated]]
typedef int oldh_t DEP("h1");
struct DEPR Hc { int a; };
class Api { public: DEP("use g") int f(int); DEPR int data; int ok; enum Mode { m0, m1 DEPR }; };
namespace api { using id_t [[deprecated("id")]] = unsigned; enum class DEPR Col { red, blue }; inline id_t mk() { return 1; } }
