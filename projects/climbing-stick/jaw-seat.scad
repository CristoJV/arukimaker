// Sección transversal desde la boca hacia el asiento. El fondo es una media elipse.
function seat_section(mouth, throat, extra_depth, reach) =
    let(
        r = throat/2,
        lip = mouth/2,
        back = r + extra_depth,
        neck = 0.72*back,
        entry = 0.53*neck,
        flank = [for (i = [0:8])
            let(t = i/8, eased = t*t*(3-2*t))
            [entry+(neck-entry)*t, lip+(r-lip)*eased]]
    )
    concat(
        [[-reach, -lip]],
        [for (p = flank) [p.x, -p.y]],
        [for (i = [1:24]) let(a = -90+i*7.5)
            [neck+(back-neck)*cos(a), r*sin(a)]],
        [for (i = [7:-1:0]) flank[i]],
        [[-reach, lip]]
    );

// Cada estación indica la posición a lo largo del canal y el desplazamiento del fondo.
module jaw_seat(mouth, throat, extra_depth, stations, reach) {
    section = seat_section(mouth, throat, extra_depth, reach);
    n = len(section);
    last = len(stations)-1;
    cap = (last+1)*n;

    polyhedron(
        points=concat(
            [for (station = stations, p = section) [p.x+station.y, p.y, station.x]],
            [[stations[0].y, 0, stations[0].x], [stations[last].y, 0, stations[last].x]]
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
