struct P { int a, b; }; int y6 = (struct P){1, 2}.a; int y7 = (&(struct P){1, 2})->b; int y8 = (*&(struct P){1, 2}).b;
