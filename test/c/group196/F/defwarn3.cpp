class P1 { public: P1() = default; private: const long q; };
namespace n { struct P2 { P2() = default; const long q; }; class P3 { public: P3() = default; const long q; }; }
struct O { struct I { I() = default; const int z; }; };
