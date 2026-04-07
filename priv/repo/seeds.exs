alias QuizApp.Repo
alias QuizApp.Quizzes.{Quiz, Question, Option}
alias QuizApp.Accounts.User

# --- Users (idempotent via on_conflict) ---

Repo.insert!(%User{name: "Alice Johnson", email: "alice@example.com"},
  on_conflict: :nothing,
  conflict_target: :email
)

Repo.insert!(%User{name: "Bob Smith", email: "bob@example.com"},
  on_conflict: :nothing,
  conflict_target: :email
)

# --- Skip quiz seeding if quizzes already exist ---

if Repo.aggregate(Quiz, :count) > 0 do
  IO.puts("Seeds: quizzes already exist, skipping")
else
  # --- Quiz 1: AI Agent Fundamentals ---

  quiz1 = Repo.insert!(%Quiz{
    title: "AI Agent Fundamentals",
    description: "Test your knowledge of AI agent architecture, tool use, and agentic design patterns."
  })

  quiz1_questions = [
    %{
      body: "What is the primary difference between a standard LLM call and an AI agent?",
      explanation: "AI agents operate in a loop — they can plan, use tools, observe results, and iterate, rather than producing a single response.",
      position: 1,
      options: [
        %{body: "Agents use larger models", is_correct: false},
        %{body: "Agents can autonomously plan, use tools, and iterate in a loop", is_correct: true},
        %{body: "Agents always require human approval for every step", is_correct: false},
        %{body: "Agents only work with structured data", is_correct: false}
      ]
    },
    %{
      body: "In the ReAct (Reasoning + Acting) pattern, what does the agent do after taking an action?",
      explanation: "ReAct interleaves reasoning and acting: the agent thinks, acts, then observes the result before deciding the next step.",
      position: 2,
      options: [
        %{body: "Immediately returns the final answer", is_correct: false},
        %{body: "Observes the result and reasons about the next step", is_correct: true},
        %{body: "Resets its context window", is_correct: false},
        %{body: "Switches to a different model", is_correct: false}
      ]
    },
    %{
      body: "What is 'tool use' (function calling) in the context of AI agents?",
      explanation: "Tool use allows the model to output structured calls to external functions (APIs, databases, code execution) and incorporate results.",
      position: 3,
      options: [
        %{body: "The model directly executes Python code internally", is_correct: false},
        %{body: "The model generates structured calls to external functions that are executed by the host system", is_correct: true},
        %{body: "The model downloads and installs software packages", is_correct: false},
        %{body: "The model accesses the internet through a built-in browser", is_correct: false}
      ]
    },
    %{
      body: "What is a 'system prompt' used for when building an AI agent?",
      explanation: "The system prompt sets the agent's persona, constraints, available tools, and behavioral guidelines before any user interaction.",
      position: 4,
      options: [
        %{body: "To fine-tune the model weights at runtime", is_correct: false},
        %{body: "To define the agent's role, constraints, and available tools", is_correct: true},
        %{body: "To store conversation history permanently", is_correct: false},
        %{body: "To encrypt communication between user and model", is_correct: false}
      ]
    },
    %{
      body: "What is the main risk of giving an AI agent access to irreversible actions (e.g., deleting files, sending emails)?",
      explanation: "Without human-in-the-loop safeguards, autonomous agents can take harmful actions that cannot be undone, especially when they misinterpret instructions.",
      position: 5,
      options: [
        %{body: "It makes the agent slower", is_correct: false},
        %{body: "It increases API costs significantly", is_correct: false},
        %{body: "The agent may take harmful, unrecoverable actions due to misinterpretation", is_correct: true},
        %{body: "It violates the model's license agreement", is_correct: false}
      ]
    },
    %{
      body: "What is 'grounding' in the context of AI agents?",
      explanation: "Grounding connects the agent's responses to real, verifiable data sources (documents, APIs, databases) rather than relying solely on parametric knowledge.",
      position: 6,
      options: [
        %{body: "Running the model on local hardware instead of cloud", is_correct: false},
        %{body: "Connecting the agent's responses to real, verifiable data sources", is_correct: true},
        %{body: "Reducing the model's temperature to zero", is_correct: false},
        %{body: "Training the model on domain-specific data", is_correct: false}
      ]
    }
  ]

  for q_attrs <- quiz1_questions do
    question = Repo.insert!(%Question{
      body: q_attrs.body,
      explanation: q_attrs.explanation,
      position: q_attrs.position,
      quiz_id: quiz1.id
    })

    for opt <- q_attrs.options do
      Repo.insert!(%Option{
        body: opt.body,
        is_correct: opt.is_correct,
        question_id: question.id
      })
    end
  end

  # --- Quiz 2: Prompt Engineering ---

  quiz2 = Repo.insert!(%Quiz{
    title: "Prompt Engineering",
    description: "Test your understanding of prompt design techniques for getting the best results from large language models."
  })

  quiz2_questions = [
    %{
      body: "What is 'few-shot prompting'?",
      explanation: "Few-shot prompting provides several examples of the desired input-output pattern before the actual query, helping the model understand the expected format and behavior.",
      position: 1,
      options: [
        %{body: "Training the model on a small dataset", is_correct: false},
        %{body: "Providing example input-output pairs in the prompt to guide the model's response", is_correct: true},
        %{body: "Limiting the model to only a few tokens of output", is_correct: false},
        %{body: "Sending multiple prompts in rapid succession", is_correct: false}
      ]
    },
    %{
      body: "What is 'chain-of-thought' (CoT) prompting?",
      explanation: "Chain-of-thought prompting encourages the model to show its reasoning step by step, which improves accuracy on complex tasks like math and logic.",
      position: 2,
      options: [
        %{body: "Chaining multiple API calls together", is_correct: false},
        %{body: "Asking the model to explain its reasoning step by step before giving the final answer", is_correct: true},
        %{body: "Using multiple models in sequence", is_correct: false},
        %{body: "Generating multiple responses and picking the best one", is_correct: false}
      ]
    },
    %{
      body: "Why is it important to specify the output format in a prompt (e.g., 'respond in JSON')?",
      explanation: "Specifying output format ensures the response is structured and machine-parseable, which is critical for downstream processing in applications.",
      position: 3,
      options: [
        %{body: "It reduces the cost of the API call", is_correct: false},
        %{body: "It makes the model run faster", is_correct: false},
        %{body: "It ensures consistent, parseable output for downstream processing", is_correct: true},
        %{body: "It prevents the model from hallucinating", is_correct: false}
      ]
    },
    %{
      body: "What is the purpose of a 'delimiter' in prompt engineering (e.g., using triple backticks or XML tags)?",
      explanation: "Delimiters clearly separate different sections of the prompt (instructions, context, user input) to prevent confusion and prompt injection.",
      position: 4,
      options: [
        %{body: "To make the prompt look more professional", is_correct: false},
        %{body: "To clearly separate sections of the prompt and prevent injection attacks", is_correct: true},
        %{body: "To compress the prompt to use fewer tokens", is_correct: false},
        %{body: "To enable syntax highlighting in the response", is_correct: false}
      ]
    },
    %{
      body: "What does 'temperature' control in LLM generation?",
      explanation: "Temperature controls randomness: lower values (e.g., 0) make output more deterministic and focused, while higher values increase creativity and variety.",
      position: 5,
      options: [
        %{body: "The speed of token generation", is_correct: false},
        %{body: "The maximum number of tokens in the response", is_correct: false},
        %{body: "The randomness/creativity of the output", is_correct: true},
        %{body: "The model's memory capacity", is_correct: false}
      ]
    },
    %{
      body: "What is 'role prompting' and why is it effective?",
      explanation: "Assigning the model a specific role (e.g., 'You are an expert database engineer') activates relevant knowledge patterns and produces more focused, domain-appropriate responses.",
      position: 6,
      options: [
        %{body: "Assigning a persona to the model to activate relevant knowledge and improve response quality", is_correct: true},
        %{body: "Creating separate user accounts for different use cases", is_correct: false},
        %{body: "Using role-based access control on the API", is_correct: false},
        %{body: "Splitting a prompt across multiple system messages", is_correct: false}
      ]
    }
  ]

  for q_attrs <- quiz2_questions do
    question = Repo.insert!(%Question{
      body: q_attrs.body,
      explanation: q_attrs.explanation,
      position: q_attrs.position,
      quiz_id: quiz2.id
    })

    for opt <- q_attrs.options do
      Repo.insert!(%Option{
        body: opt.body,
        is_correct: opt.is_correct,
        question_id: question.id
      })
    end
  end

  IO.puts("Seeds inserted: 2 users, 2 quizzes with #{length(quiz1_questions) + length(quiz2_questions)} questions total")
end
