#!/usr/bin/env python3
"""
Example client for Self-Hosted GLM 5.2 LLM
Demonstrates how to interact with the llama.cpp server
"""

from openai import OpenAI
import sys


def create_client(base_url: str = "http://127.0.0.1:1337/v1") -> OpenAI:
    """Create an OpenAI-compatible client pointing to local server."""
    return OpenAI(
        base_url=base_url,
        api_key="not-needed"  # Local server doesn't require API key
    )


def chat_completion(client: OpenAI, message: str, model: str = "GLM-5.2") -> str:
    """Send a chat completion request and return the response."""
    response = client.chat.completions.create(
        model=model,
        messages=[
            {"role": "system", "content": "You are a helpful assistant."},
            {"role": "user", "content": message}
        ],
        temperature=0.7,
        max_tokens=1024
    )
    return response.choices[0].message.content


def stream_completion(client: OpenAI, message: str, model: str = "GLM-5.2"):
    """Stream a chat completion response."""
    stream = client.chat.completions.create(
        model=model,
        messages=[
            {"role": "system", "content": "You are a helpful assistant."},
            {"role": "user", "content": message}
        ],
        temperature=0.7,
        max_tokens=1024,
        stream=True
    )
    
    for chunk in stream:
        if chunk.choices[0].delta.content is not None:
            print(chunk.choices[0].delta.content, end="", flush=True)
    print()


def interactive_mode(client: OpenAI):
    """Run an interactive chat session."""
    print("=== Self-Hosted GLM 5.2 Interactive Chat ===")
    print("Type 'quit' or 'exit' to stop.")
    print("Type 'stream' to toggle streaming mode.")
    print("-" * 50)
    
    streaming = False
    
    while True:
        try:
            user_input = input("\nYou: ").strip()
            
            if user_input.lower() in ['quit', 'exit', 'q']:
                print("Goodbye!")
                break
            
            if user_input.lower() == 'stream':
                streaming = not streaming
                print(f"Streaming mode: {'ON' if streaming else 'OFF'}")
                continue
            
            if not user_input:
                continue
            
            print("\nAssistant: ", end="", flush=True)
            
            if streaming:
                stream_completion(client, user_input)
            else:
                response = chat_completion(client, user_input)
                print(response)
        
        except KeyboardInterrupt:
            print("\n\nGoodbye!")
            break
        except Exception as e:
            print(f"\nError: {e}")


def main():
    """Main entry point."""
    base_url = "http://127.0.0.1:1337/v1"
    
    if len(sys.argv) > 1:
        base_url = sys.argv[1]
    
    print(f"Connecting to: {base_url}")
    client = create_client(base_url)
    
    # Test connection
    try:
        response = chat_completion(client, "Say 'Connection successful!' in 3 words or less.")
        print(f"Server response: {response}")
    except Exception as e:
        print(f"Error connecting to server: {e}")
        print("Make sure llama-server is running.")
        sys.exit(1)
    
    # Run interactive mode
    interactive_mode(client)


if __name__ == "__main__":
    main()
