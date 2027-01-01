struct P { int a, b; }; struct P pr = *&(struct P){1, 2}; struct P ps[2] = { (struct P){1, 2}, *&(struct P){3, 4} }; struct Q { struct P p; int k; } qq = { *&(struct P){1, 2}, (struct P){5, 6}.b };
