// Sección transversal desde la boca hacia el asiento. El fondo es una media elipse.
function seat_section(mouth, throat, extra_depth, flare, scale, reach) =
    let(
        r = throat/2,
        lip = r + flare*(mouth-throat)/2,
        back = r + flare*extra_depth,
        neck = flare*0.72*(r+extra_depth),
        entry = -2*(1-flare) + 0.53*neck,
        flank = [for (i = [0:8])
            let(t = i/8, eased = t*t*(3-2*t))
            [scale*(entry+(neck-entry)*t), scale*(lip+(r-lip)*eased)]]
    )
    concat(
        [[-reach, -scale*lip]],
        [for (p = flank) [p.x, -p.y]],
        [for (i = [1:24]) let(a = -90+i*7.5)
            scale*[neck+(back-neck)*cos(a), r*sin(a)]],
        [for (i = [7:-1:0]) flank[i]],
        [[-reach, scale*lip]]
    );

// Cada estación indica posición longitudinal, proporción de ensanche y escala de sección.
module jaw_seat(mouth, throat, extra_depth, stations, reach) {
    profiles = [for (station = stations)
        seat_section(mouth, throat, extra_depth, station.y, station.z, reach)];
    n = len(profiles[0]);
    last = len(stations)-1;
    cap = (last+1)*n;

    polyhedron(
        points=concat(
            [for (j = [0:last], p = profiles[j]) [p.x, p.y, stations[j].x]],
            [[0, 0, stations[0].x], [0, 0, stations[last].x]]
        ),
        faces=concat(
            [for (i = [0:n-1]) [cap,i,(i+1)%n]],
            [for (j = [0:last-1], i = [0:n-1])
                let(a=j*n+i, b=j*n+(i+1)%n, c=b+n, d=a+n)
                each [[a,d,c], [a,c,b]]],
            [for (i = [0:n-1]) [cap+1,last*n+(i+1)%n,last*n+i]]
        ),
        convexity=6
    );
}
