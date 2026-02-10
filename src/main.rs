use serde::{Deserialize, Serialize};
use std::env;
use std::fs;
use std::path::PathBuf;

#[derive(Serialize)]
struct ChatRequest {
    model: String,
    messages: Vec<Message>,
    temperature: f32,
}

#[derive(Serialize, Deserialize)]
struct Message {
    role: String,
    content: String,
}

#[derive(Deserialize)]
struct ChatResponse {
    choices: Vec<Choice>,
}

#[derive(Deserialize)]
struct Choice {
    message: Message,
}

fn get_api_key() -> Result<String, String> {
    let home = env::var("HOME")
        .or_else(|_| env::var("USERPROFILE"))
        .map_err(|_| "Could not determine home directory".to_string())?;
    
    let mut config_path = PathBuf::from(home);
    config_path.push(".kak");
    
    fs::read_to_string(&config_path)
        .map(|s| s.trim().to_string())
        .map_err(|_| format!(
            "Could not read API key from {}. Please create this file with your OpenAI API key.",
            config_path.display()
        ))
}

fn get_powershell_command(task_description: &str, api_key: &str) -> Result<String, Box<dyn std::error::Error>> {
    let system_prompt = "You are a PowerShell expert. The user will describe a task in natural language, and you must respond with ONLY the PowerShell command that accomplishes that task. Do not include any explanations, markdown formatting, or additional text - just the raw PowerShell command.";
    
    let request = ChatRequest {
        model: "gpt-4o-mini".to_string(),
        messages: vec![
            Message {
                role: "system".to_string(),
                content: system_prompt.to_string(),
            },
            Message {
                role: "user".to_string(),
                content: format!("Task: {}", task_description),
            },
        ],
        temperature: 0.3,
    };
    
    let client = reqwest::blocking::Client::new();
    let response = client
        .post("https://api.openai.com/v1/chat/completions")
        .header("Authorization", format!("Bearer {}", api_key))
        .header("Content-Type", "application/json")
        .json(&request)
        .send()?;
    
    if !response.status().is_success() {
        let status = response.status();
        let error_text = response.text().unwrap_or_else(|_| "Unknown error".to_string());
        return Err(format!("API request failed with status {}: {}", status, error_text).into());
    }
    
    let chat_response: ChatResponse = response.json()?;
    
    let command = chat_response
        .choices
        .first()
        .ok_or("No response from API")?
        .message
        .content
        .trim()
        .to_string();
    
    // Remove markdown code blocks if present
    let command = command
        .strip_prefix("```powershell")
        .or_else(|| command.strip_prefix("```"))
        .unwrap_or(&command)
        .strip_suffix("```")
        .unwrap_or(&command)
        .trim()
        .to_string();
    
    Ok(command)
}

fn main() {
    let args: Vec<String> = env::args().collect();
    
    if args.len() < 2 {
        eprintln!("Usage: kak <task description>");
        eprintln!("Example: kak \"find all txt files in current directory\"");
        std::process::exit(1);
    }
    
    // Join all arguments after the program name as the task description
    let task_description = args[1..].join(" ");
    
    let api_key = match get_api_key() {
        Ok(key) => key,
        Err(e) => {
            eprintln!("Error: {}", e);
            std::process::exit(1);
        }
    };
    
    match get_powershell_command(&task_description, &api_key) {
        Ok(command) => {
            println!("{}", command);
        }
        Err(e) => {
            eprintln!("Error: {}", e);
            std::process::exit(1);
        }
    }
}
