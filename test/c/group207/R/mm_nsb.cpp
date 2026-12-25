namespace n { struct n { int a; }; int k; }
namespace m { struct m { int b; }; }
namespace q { namespace r { struct q { int c; }; } }
using namespace q;
int main() { n::n y; m::m z; q::r::q w; ::n::k = 1; return n::k - 1; }
