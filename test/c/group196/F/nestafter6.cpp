struct O { struct I { O o; }; int q; };
struct Q { struct I; int q; };
struct Q::I { Q o; int s; };
