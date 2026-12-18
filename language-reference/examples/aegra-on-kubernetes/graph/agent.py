# SPDX-License-Identifier: Apache-2.0
# Copyright 2026 Cognitio s.r.l.

"""A graph with one node, which answers the last message with the number of
words it holds. It calls no model, so it runs with no key."""

from langchain_core.messages import AIMessage
from langgraph.graph import END, START, MessagesState, StateGraph


def count_words(state: MessagesState) -> dict:
    """Answers the last message with the number of words it holds."""
    messages = state["messages"]
    words = len(str(messages[-1].content).split()) if messages else 0
    return {"messages": [AIMessage(content=f"Words in your message: {words}.")]}


graph = (
    StateGraph(MessagesState)
    .add_node("count_words", count_words)
    .add_edge(START, "count_words")
    .add_edge("count_words", END)
    .compile()
)
