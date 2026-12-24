// noise 0.1.1 -- smooth random values for worlds, clouds, water and wobble (value noise; the same seed gives the same world on every phone).   #import <noise>   (license: MPL-2.0)
//   using Noise;   // the short form: then write the calls without Noise::   (the full form Noise::name(...) always works)
//   Noise n = Noise::make(42);
//   double h = n.at(x * 0.1, y * 0.1);           // 0 .. 1; a bigger step between points = a rougher land
//   double f = n.fbm(x * 0.05, y * 0.05, 4);     // 4 layers added (each finer and weaker): hills with small bumps, 0 .. 1
//   double w = n.at1(t);                          // a line (time): 0 .. 1, smooth
#import <stdlib>

struct Noise {
    i64 seed;

    static Noise make(i64 seed) {
        Noise n;
        n.seed = seed;
        return n;
    }

    // a number 0 .. 1 for a whole point (a hash of x, y and the seed)
    double lattice(self, i64 x, i64 y) {
        i64 h = (x * 374761393 + y * 668265263 + self.seed * 1274126177) & 4294967295;
        h = ((h xor (h >> 13)) * 1274126177) & 4294967295;
        h = h xor (h >> 16);
        return (double)(h & 65535) / 65535.0;
    }

    static double fade(double t) { return t * t * (3.0 - 2.0 * t); }

    double at(self, double x, double y) {
        double fx = Math::floor(x);
        double fy = Math::floor(y);
        i64 ix = (i64)fx;
        i64 iy = (i64)fy;
        double tx = Noise::fade(x - fx);
        double ty = Noise::fade(y - fy);
        double a = self.lattice(ix, iy);
        double b = self.lattice(ix + 1, iy);
        double c = self.lattice(ix, iy + 1);
        double d = self.lattice(ix + 1, iy + 1);
        double top = a + (b - a) * tx;
        double bot = c + (d - c) * tx;
        return top + (bot - top) * ty;
    }

    double at1(self, double t) { return self.at(t, 0.5); }

    // layers: each one twice as fine and half as strong; the sum is brought back to 0 .. 1
    double fbm(self, double x, double y, i64 layers) {
        double sum = 0.0;
        double amp = 1.0;
        double total = 0.0;
        double fx = x;
        double fy = y;
        for i = 0 < layers; i++ {
            sum += amp * self.at(fx, fy);
            total += amp;
            amp = amp * 0.5;
            fx = fx * 2.0;
            fy = fy * 2.0;
        }
        return sum / total;
    }
}
