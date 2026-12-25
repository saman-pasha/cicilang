struct Tk { enum Kind { Num = 3, Op }; int k; static int s; int m(); static int st(); }; struct Dk : Tk { int z; };
int j() { Tk::Bad *b; return 0; } int k() { return sizeof(Tk::Worse); } int l() { return Dk::none; } int m() { return Dk::Num + Dk::st(); }
