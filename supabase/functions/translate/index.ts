// ==============================================================================
// LEARN ENGLISH - TRANSLATOR SUPABASE EDGE FUNCTION (translate/index.ts)
// Secure Server-Side Translator with Contextual Usage Sentences
// ==============================================================================

import { serve } from "https://deno.land/std@0.168.0/http/server.ts";

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
};

interface TranslatePayload {
  text: string;
  source_lang: string; // 'en' | 'id'
  target_lang: string; // 'id' | 'en'
}

serve(async (req: Request) => {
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

    const { text, source_lang = "en", target_lang = "id" }: TranslatePayload = await req.json();

    if (!text || text.trim().length === 0) {
      return new Response(
        JSON.stringify({ error: "Input text cannot be empty" }),
        { status: 400, headers: { ...corsHeaders, "Content-Type": "application/json" } }
      );
    }

    const geminiApiKey = Deno.env.get("GEMINI_API_KEY");
    if (!geminiApiKey) {
      return new Response(
        JSON.stringify({
          success: false,
          status: "CONFIG_REQUIRED",
          message: "Translation service backend is ready! Configure `GEMINI_API_KEY` in Supabase Secrets for live translations.",
        }),
        { status: 200, headers: { ...corsHeaders, "Content-Type": "application/json" } }
      );
    }

    const prompt = `
Translate the following text from ${source_lang === "en" ? "English" : "Indonesian"} to ${target_lang === "id" ? "Indonesian" : "English"}.
Provide your response strictly in the following JSON format:
{
  "translated_text": "<accurate, natural translation>",
  "example_sentence": "<one short example sentence demonstrating usage in target language>",
  "example_translation": "<translation of the example sentence>"
}

Text to translate:
"${text}"
`;

    const response = await fetch(
      `https://generativelanguage.googleapis.com/v1beta/models/gemini-1.5-flash:generateContent?key=${geminiApiKey}`,
      {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({
          contents: [{ role: "user", parts: [{ text: prompt }] }],
          generationConfig: {
            temperature: 0.3,
            responseMimeType: "application/json",
          },
        }),
      }
    );

    if (!response.ok) {
      return new Response(
        JSON.stringify({ error: "Translation API error", details: await response.text() }),
        { status: 502, headers: { ...corsHeaders, "Content-Type": "application/json" } }
      );
    }

    const data = await response.json();
    const rawResult = data.candidates?.[0]?.content?.parts?.[0]?.text;
    const parsed = JSON.parse(rawResult || "{}");

    return new Response(
      JSON.stringify({
        success: true,
        source_lang,
        target_lang,
        original_text: text,
        translated_text: parsed.translated_text || "",
        example_sentence: parsed.example_sentence || "",
        example_translation: parsed.example_translation || "",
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
