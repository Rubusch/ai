# lightRAG (graphRAG approach)
LightRAG is a Graph-based Retrieval-Augmented Generation (Graph RAG) system that builds a knowledge graph of entities and relationships from your documents, rather than relying only on flat text-chunk similarity like standard RAG.

| Tool | Best Use Case | Why It Excels There |
| :--- | :--- | :--- |
| **LightRAG** *(Graph RAG)* | **Complex technical manuals, multi-step hardware workflows, and cross-referenced docs** (e.g., Xilinx TRMs + SWUpdate docs + Yocto BSP guides). | Answers *"How does X affect Y across subsystems?"* even when the answer is split across 5 different chapters or PDFs that don't share the exact same keywords. |
| **Open WebUI Built-In RAG** *(Vector RAG)* | **Quick single-document lookups** (e.g., checking a pinout table or single datasheet). | Zero indexing LLM overhead—fast chunk upload for simple one-off lookups. |
| **OpenCode** *(Direct File / AST / Grep)* | **Active source code repositories & XML/YAML scripts** (like your `enclustra-rdg` repo). | Reads exact, live line numbers and symbols directly on disk without chunking or stale graph indexes. |

What LightRAG Actually Does Under the Hood
Step 1: Entity & Relationship Extraction (Indexing): When you upload PDFs or manuals, LightRAG uses your local LLM (Strata or vLLM) to extract key entities (e.g., ZynqMP, BOOT.bin, SWUpdate, QSPI, s25fl512s, U-Boot) and the relationships between them (e.g., SWUpdate → updates → BOOT.bin via MTD partition), storing them in a graph alongside standard vector embeddings.

Step 2: Dual-Level Retrieval (Querying): When you ask a question, LightRAG queries at two levels simultaneously:
- Low-level (local): Pinpoints exact entities, register names, or specific hardware specs.
- High-level (global): Traverses connected graph nodes to synthesize cross-document workflows, dependencies, and big-picture architecture.
- hybrid (Default): Combines both graph traversal and vector search to give your LLM the exact connected facts.

## Build
```
docker build -t lightrag-local .
```

## Setup
```
./setup.sh
```

## Usage
start
```
$ docker start lightrag
```

stop
```
$ docker stop lightrag
```

## Config
In Open WebUI http://192.168.123.7:3000, go to Admin Panel → Settings → Connections → OpenAI API → Add Connection:
- URL: `http://lightrag:9621/v1`
- Key: not-needed
