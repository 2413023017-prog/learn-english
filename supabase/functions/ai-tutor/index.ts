// ==============================================================================
// LEARN ENGLISH - AI TUTOR SUPABASE EDGE FUNCTION (ai-tutor/index.ts)
// Secure Server-Side AI Gateway with CEFR-adaptive Prompt Engineering
// ==============================================================================

import { serve } from "https://deno.land/std@0.168.0/http/server.ts";

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
};

interface RequestPayload {
  conversation_id?: string;
  message: string;
  level?: string; // 'A1' | 'A2' | 'B1' | 'B2' | 'C1' | 'C2'
  preferred_language?: string; // 'id' | 'en'
}

serve(async (req: Request) => {
  // Handle CORS preflight
  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }

  try {
    const authHeader = req.headers.get("Authorization");
    if (!authHeader) {
      return new Response(
        JSON.stringify({ error: "Missing authorization token" }),
        { status: 401, headers: { ...corsHeaders, "Content-Type": "application/json" } }
      );
    }

    const payload: RequestPayload = await req.json();
    const { message, level = "A1", preferred_language = "id" } = payload;

    if (!message || message.trim().length === 0) {
      return new Response(
        JSON.stringify({ error: "Message cannot be empty" }),
        { status: 400, headers: { ...corsHeaders, "Content-Type": "application/json" } }
      );
    }

    const geminiApiKey = Deno.env.get("GEMINI_API_KEY");
    if (!geminiApiKey) {
      return new Response(
        JSON.stringify({
          success: false,
          status: "CONFIG_REQUIRED",
          reply: "The AI Tutor backend is ready! Please configure `GEMINI_API_KEY` in your Supabase project Edge Function Secrets to enable live AI responses.",
          tips: ["Add GEMINI_API_KEY to Supabase Secrets", "Run `supabase secrets set GEMINI_API_KEY=your_key`"],
        }),
        { status: 200, headers: { ...corsHeaders, "Content-Type": "application/json" } }
      );
    }

    // Build pedagogical system instructions based on CEFR level
    const systemInstruction = `
You are an expert, friendly English tutor for the 'LEARN ENGLISH' mobile application.
The learner's current CEFR level is ${level}.
Their native language is Indonesian (preferred explanation language: ${preferred_language}).

Guidelines:
1. Level Adaptation:
   - For A1-A2: Keep sentences concise and clear. Explain grammatical concepts using simple words and Indonesian explanations when helpful.
   - For B1-B2: Use standard natural English. Encourage longer expressions and provide explanations in English with optional Indonesian notes for tricky concepts.
   - For C1-C2: Engage in sophisticated, nuanced discussions. Highlight collocations, idioms, and subtle stylistic nuances.
2. If the user makes a grammar or vocabulary mistake, gently correct it under a designated 'Correction & Feedback' note.
3. Be motivating, supportive, and pedagogically sound.
`;

    const response = await fetch(
      `https://generativelanguage.googleapis.com/v1beta/models/gemini-1.5-flash:generateContent?key=${geminiApiKey}`,
      {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({
          contents: [
            {
              role: "user",
              parts: [{ text: `${systemInstruction}\n\nLearner Message: ${message}` }],
            },
          ],
          generationConfig: {
            temperature: 0.7,
            maxOutputTokens: 800,
          },
        }),
      }
    );

    if (!response.ok) {
      const errText = await response.text();
      return new Response(
        JSON.stringify({ error: "AI service provider error", details: errText }),
        { status: 502, headers: { ...corsHeaders, "Content-Type": "application/json" } }
      );
    }

    const data = await response.json();
    const replyText =
      data.candidates?.[0]?.content?.parts?.[0]?.text || "I am here to help you practice English!";

    return new Response(
      JSON.stringify({
        success: true,
        reply: replyText,
        level: level,
      }),
      { status: 200, headers: { ...corsHeaders, "Content-Type": "application/json" } }
    );
  } catch (err: any) {
    return new Response(
      JSON.stringify({ error: err.message || "Internal server error" }),
      { status: 500, headers: { ...corsHeaders, "Content-Type": "application/json" } }
    );
  }
});
