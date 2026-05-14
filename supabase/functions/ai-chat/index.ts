import OpenAI from "npm:openai@4.104.0";

type ChatRequest = {
  message?: string;
  messageCount?: number;
  history?: Array<{ role: "user" | "assistant"; content: string }>;
};

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
};

const crisisWords = [
  "suicide",
  "kill myself",
  "end my life",
  "self harm",
  "self-harm",
  "harm myself",
  "want to die",
  "i want to die",
  "violent thoughts",
  "hurt someone",
  "kill someone",
];

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: corsHeaders });

  try {
    const body = (await req.json()) as ChatRequest;
    const message = (body.message ?? "").trim();
    const messageCount = body.messageCount ?? 0;
    const history = body.history ?? [];
    const lower = message.toLowerCase();
    const crisisDetected = crisisWords.some((word) => lower.includes(word));

    if (!message) {
      return json({ reply: "I am here with you. What feels most present right now?", urgency: "low", crisisDetected: false, recommendedProfessional: null, mode: "chat" });
    }

    if (crisisDetected) {
      return json({
        reply: "You Are Not Alone. Your safety matters right now. Please reach urgent support, contact someone trusted, or talk to a professional immediately.",
        urgency: "critical",
        crisisDetected: true,
        recommendedProfessional: "psychiatrist",
        mode: "crisis",
      });
    }

    if (messageCount >= 3) {
      return json({
        reply: "I am still here with you. It may help to speak with someone who can support you more deeply now.",
        urgency: "medium",
        crisisDetected: false,
        recommendedProfessional: recommendProfessional(message),
        mode: "handoff",
      });
    }

    const apiKey = Deno.env.get("OPENAI_API_KEY");
    if (!apiKey) {
      return json({
        reply: "I hear you. Let us slow this down together. What is the heaviest part of this moment?",
        urgency: "low",
        crisisDetected: false,
        recommendedProfessional: recommendProfessional(message),
        mode: "chat",
      });
    }

    const openai = new OpenAI({ apiKey });
    const completion = await openai.chat.completions.create({
      model: "gpt-4o-mini",
      messages: [
        {
          role: "system",
          content:
            "You are PSYCHAM, a warm mental-health support companion. Be gentle, brief, non-clinical, and emotionally validating. Do not diagnose. Encourage professional help when appropriate.",
        },
        ...history.slice(-6),
        { role: "user", content: message },
      ],
      max_tokens: 180,
      temperature: 0.7,
    });

    return json({
      reply: completion.choices[0]?.message?.content ?? "I am here with you. Let us take one small step.",
      urgency: "low",
      crisisDetected: false,
      recommendedProfessional: recommendProfessional(message),
      mode: "chat",
    });
  } catch (error) {
    return json({
      reply: "I am here with you. Something got in the way, but you can try again in a moment.",
      urgency: "low",
      crisisDetected: false,
      recommendedProfessional: null,
      mode: "fallback",
    });
  }
});

function json(data: unknown, status = 200) {
  return new Response(JSON.stringify(data), {
    status,
    headers: { ...corsHeaders, "Content-Type": "application/json" },
  });
}

function recommendProfessional(message: string) {
  const text = message.toLowerCase();
  if (text.includes("suicide") || text.includes("unstable") || text.includes("violent")) return "psychiatrist";
  if (text.includes("trauma") || text.includes("anxiety") || text.includes("sad")) return "psychologist";
  if (text.includes("grief") || text.includes("stress") || text.includes("overwhelm")) return "therapist";
  if (text.includes("faith") || text.includes("pray") || text.includes("spiritual")) return "faith_counsellor";
  return "counsellor";
}
