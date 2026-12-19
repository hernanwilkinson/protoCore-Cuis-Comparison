#!/usr/bin/env python3
"""Draws the charts of the report as SVG, in English and Spanish.

Run from anywhere: python3 report/charts/make_charts.py
The numbers are the ones in the tables of the report.
"""
import math
import os

HERE = os.path.dirname(os.path.abspath(__file__))
WIDTH = 760
FONT = "font-family='-apple-system,Segoe UI,Helvetica,Arial,sans-serif'"
INK = "#1f2937"
MUTED = "#6b7280"
GRID = "#e5e7eb"
BLUE = "#1d4ed8"
LIGHT_BLUE = "#60a5fa"
AMBER = "#b45309"
LIGHT_AMBER = "#f59e0b"
GREEN = "#047857"
GRAY = "#6b7280"

LIVE_OBJECTS = [1, 256, 4096, 65536, 262144]


def number(value, language):
    if value < 100 and abs(value - round(value)) > 1e-9:
        text = f"{value:.1f}"
    else:
        text = f"{int(round(value)):,}"
    if language == "es":
        text = text.replace(",", "\u00a0").replace(".", ",").replace("\u00a0", ".")
    return text


def escape(text):
    return text.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;")


def text(x, y, content, size=12, fill=INK, anchor="start", weight="normal"):
    return (f"<text x='{x:.1f}' y='{y:.1f}' font-size='{size}' fill='{fill}' "
            f"text-anchor='{anchor}' font-weight='{weight}'>{escape(content)}</text>")


def document(height, title, body):
    return "\n".join([
        f"<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 {WIDTH} {height}' "
        f"width='{WIDTH}' height='{height}' {FONT} role='img'>",
        f"<title>{escape(title)}</title>",
        f"<rect width='{WIDTH}' height='{height}' fill='#ffffff'/>",
        text(20, 30, title, size=15, weight="600"),
        *body,
        "</svg>", ""])


def spread(positions, gap=15):
    """Moves label positions apart so that none is closer than gap to the next."""
    order = sorted(range(len(positions)), key=lambda index: positions[index])
    placed = list(positions)
    for previous, current in zip(order, order[1:]):
        if placed[current] - placed[previous] < gap:
            placed[current] = placed[previous] + gap
    return placed


def line_chart(title, y_title, x_title, x_labels, series, y_range, y_ticks, language):
    height = 420
    left, right, top, bottom = 70, 215, 70, 360
    low, high = (math.log10(bound) for bound in y_range)

    def x_of(index):
        return left + index * (WIDTH - left - right) / (len(x_labels) - 1)

    def y_of(value):
        return bottom - (math.log10(value) - low) / (high - low) * (bottom - top)

    body = [text(20, 52, y_title, fill=MUTED)]
    for tick in y_ticks:
        body.append(f"<line x1='{left}' x2='{WIDTH - right}' y1='{y_of(tick):.1f}' "
                    f"y2='{y_of(tick):.1f}' stroke='{GRID}'/>")
        body.append(text(left - 8, y_of(tick) + 4, number(tick, language), fill=MUTED, anchor="end"))
    for index, label in enumerate(x_labels):
        body.append(text(x_of(index), bottom + 20, label, fill=MUTED, anchor="middle"))
    body.append(text((left + WIDTH - right) / 2, bottom + 44, x_title, fill=MUTED, anchor="middle"))
    ends = spread([y_of(values[-1]) for _, values, _, _ in series])
    for (label, values, color, dash), end in zip(series, ends):
        points = " ".join(f"{x_of(index):.1f},{y_of(value):.1f}" for index, value in enumerate(values))
        dashes = " stroke-dasharray='6 4'" if dash else ""
        body.append(f"<polyline points='{points}' fill='none' stroke='{color}' stroke-width='2.5'{dashes}/>")
        for index, value in enumerate(values):
            body.append(f"<circle cx='{x_of(index):.1f}' cy='{y_of(value):.1f}' r='3.5' fill='{color}'/>")
        body.append(text(WIDTH - right + 12, end + 4, f"{label}: {number(values[-1], language)}",
                         fill=color, weight="600"))
    return document(height, title, body)


def bar_chart(title, x_title, rows, faster_suffix, language):
    row_height = 24
    left, right, top = 300, 110, 70
    bottom = top + row_height * len(rows)
    height = bottom + 60
    low, high = math.log10(0.05), math.log10(10000)

    def x_of(value):
        return left + (math.log10(value) - low) / (high - low) * (WIDTH - left - right)

    body = []
    for tick in [0.1, 1, 10, 100, 1000, 10000]:
        strong = tick == 1
        body.append(f"<line x1='{x_of(tick):.1f}' x2='{x_of(tick):.1f}' y1='{top - 6}' y2='{bottom}' "
                    f"stroke='{INK if strong else GRID}' stroke-width='{1.2 if strong else 1}'/>")
        body.append(text(x_of(tick), bottom + 18, number(tick, language) + "×", fill=MUTED, anchor="middle"))
    body.append(text((left + WIDTH - right) / 2, bottom + 42, x_title, fill=MUTED, anchor="middle"))
    for index, (label, ratio) in enumerate(rows):
        middle = top + row_height * index + row_height / 2
        body.append(text(left - 10 if ratio >= 1 else x_of(ratio) - 10, middle + 4, label, anchor="end"))
        start, end = sorted([x_of(1), x_of(ratio)])
        color = AMBER if ratio >= 1 else GREEN
        body.append(f"<rect x='{start:.1f}' y='{middle - 7:.1f}' width='{end - start:.1f}' height='14' "
                    f"rx='2' fill='{color}'/>")
        if ratio >= 1:
            body.append(text(end + 6, middle + 4, number(ratio, language) + "×", fill=color, weight="600"))
        else:
            body.append(text(x_of(1) + 8, middle + 4, number(1 / ratio, language) + "× " + faster_suffix,
                             fill=color, weight="600"))
    return document(height, title, body)


def live_object_labels(language):
    return [number(count, language) for count in LIVE_OBJECTS]


CHARTS = {
    "write-cost": lambda language, words: line_chart(
        words["title"], words["ns"], words["live"], live_object_labels(language),
        [(words["mutable gc"], [23, 29, 104, 527, 834], BLUE, False),
         (words["mutable no gc"], [29, 28, 106, 444, 639], LIGHT_BLUE, True),
         (words["immutable"], [12, 12, 13, 18, 53], GREEN, False),
         (words["native"], [0.6, 0.6, 0.8, 1.2, 1.8], GRAY, False)],
        (0.3, 2000), [1, 10, 100, 1000], language),
    "thread-throughput": lambda language, words: line_chart(
        words["title"], words["writes"], words["threads"], ["1", "2", "4", "8"],
        [(words["one"], [44, 19, 8.1, 3.9], AMBER, False),
         (words["some"], [9.6, 10, 21, 33], BLUE, False),
         (words["many"], [1.9, 2.5, 5.1, 13], GREEN, False)],
        (1, 100), [1, 10, 100], language),
    "protocore-vs-cuis": lambda language, words: line_chart(
        words["title"], words["ns"], words["live"], live_object_labels(language),
        [(words["proto mutable"], [23, 29, 104, 527, 834], BLUE, False),
         (words["proto immutable"], [12, 12, 13, 18, 53], LIGHT_BLUE, True),
         (words["cuis copy"], [6.8, 6.6, 7.6, 9.5, 14], LIGHT_AMBER, True),
         (words["cuis in place"], [3.3, 3.2, 3.3, 5.7, 7.7], AMBER, False)],
        (1, 2000), [1, 10, 100, 1000], language),
    "protost-vs-cuis": lambda language, words: bar_chart(
        words["title"], words["ratio"],
        list(zip(words["workloads"],
                 [1 / 15, 1.5, 2.8, 4.8, 5.2, 8.0, 12, 20, 23, 27, 34, 56, 66, 69, 71, 97, 141, 214, 8646])),
        words["faster"], language),
}

WORDS = {
    "es": {
        "write-cost": {
            "title": "Una escritura mutable pasa de 23 a 834 ns al crecer los mutables vivos",
            "ns": "Nanosegundos por escritura (escala logarítmica)", "live": "Objetos vivos",
            "mutable gc": "Mutable, con GC", "mutable no gc": "Mutable, sin GC",
            "immutable": "Inmutable", "native": "Nativo"},
        "thread-throughput": {
            "title": "Con un solo mutable compartido, 8 threads escriben 11 veces menos que 1",
            "writes": "Millones de escrituras mutables por segundo (escala logarítmica)",
            "threads": "Threads", "one": "1 objeto", "some": "4.096 objetos", "many": "65.536 objetos"},
        "protocore-vs-cuis": {
            "title": "Escribir en el lugar en Cuis cuesta entre 7 y 110 veces menos que en protoCore",
            "ns": "Nanosegundos por operación (escala logarítmica)", "live": "Objetos vivos",
            "proto mutable": "protoCore, mutable", "proto immutable": "protoCore, inmutable",
            "cuis copy": "Cuis, copia modificada", "cuis in place": "Cuis, en el lugar"},
        "protost-vs-cuis": {
            "title": "protoST es más lento que Cuis en 18 de 19 cargas; la mediana es 27 veces",
            "ratio": "Tiempo de protoST dividido por el de Cuis (escala logarítmica)",
            "faster": "más rápido",
            "workloads": [
                "Concatenar strings", "Enteros grandes", "Dictionary, claves enteras", "Set",
                "Dictionary, claves String", "Aritmética entera", "collect:, select:, inject:into:",
                "Crecer un OrderedCollection", "Punto flotante", "Envíos recursivos (Fibonacci)",
                "Escribir en un WriteStream", "Objetos nuevos en 300.000 objetos", "Escrituras en un Array",
                "Escrituras a una variable de instancia", "Lo mismo, en 10.000 objetos",
                "Crear 2 millones de objetos", "Lo mismo, en 300.000 objetos", "Excepciones",
                "Fracciones exactas"]},
    },
    "en": {
        "write-cost": {
            "title": "A mutable write goes from 23 to 834 ns as live mutables grow",
            "ns": "Nanoseconds per write (log scale)", "live": "Live objects",
            "mutable gc": "Mutable, with GC", "mutable no gc": "Mutable, no GC",
            "immutable": "Immutable", "native": "Native"},
        "thread-throughput": {
            "title": "With a single shared mutable, 8 threads write 11 times less than 1",
            "writes": "Millions of mutable writes per second (log scale)",
            "threads": "Threads", "one": "1 object", "some": "4,096 objects", "many": "65,536 objects"},
        "protocore-vs-cuis": {
            "title": "Writing in place in Cuis costs 7 to 110 times less than in protoCore",
            "ns": "Nanoseconds per operation (log scale)", "live": "Live objects",
            "proto mutable": "protoCore, mutable", "proto immutable": "protoCore, immutable",
            "cuis copy": "Cuis, modified copy", "cuis in place": "Cuis, in place"},
        "protost-vs-cuis": {
            "title": "protoST is slower than Cuis in 18 of 19 workloads; the median is 27 times",
            "ratio": "protoST time divided by Cuis time (log scale)",
            "faster": "faster",
            "workloads": [
                "Concatenating strings", "Large integers", "Dictionary, integer keys", "Set",
                "Dictionary, String keys", "Integer arithmetic", "collect:, select:, inject:into:",
                "Growing an OrderedCollection", "Floating point", "Recursive sends (Fibonacci)",
                "Writing to a WriteStream", "New objects into 300,000 objects", "Writes to an Array",
                "Writes to an instance variable", "The same, over 10,000 objects",
                "Creating 2 million objects", "The same, over 300,000 objects", "Exceptions",
                "Exact fractions"]},
    },
}

if __name__ == "__main__":
    for language, charts in WORDS.items():
        for name, words in charts.items():
            path = os.path.join(HERE, f"{name}.{language}.svg")
            with open(path, "w", encoding="utf-8") as file:
                file.write(CHARTS[name](language, words))
            print(path)
