from collections import Counter

import networkx as nx

G = nx.DiGraph()

try:
    while True:
        nodes = input().strip().split(",")
        G.add_edges_from([((nodes[0]), other) for other in nodes[1:]])
except EOFError:
    pass

G.nodes["X"].update(
    {
        "fillcolor": "#ff0000",
        "style": "filled",
    }
)

for node in G.nodes:
    if G.has_edge(node, node):
        G.nodes[node].update({"color": "#ff0000", "penwidth": 4})

P = nx.nx_pydot.to_pydot(G)

# P.set_rankdir("LR")
# P.set_nodesep("1")
# P.set_ranksep("1.5")
# P.write_svg("graph.svg")

P.set_layout("fdp")
P.set_esep("1")  # not sure if this helps
P.write_svg("graph_force.svg")
