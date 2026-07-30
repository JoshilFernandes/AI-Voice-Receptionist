# Vapi Configuration

## General

**Assistant Name:** Kiezkraft AI Receptionist

**Purpose:** AI voice receptionist for a barber shop that answers calls, provides information, checks availability, books appointments, answers FAQs, and takes messages when needed.

---

## Estimated Performance

* **Estimated Cost:** ~$0.11/min
* **Estimated Latency:** ~1,720 ms
* **Model Preset:** Balanced

---

## Transcriber

* **Provider:** Deepgram
* **Model:** Nova 3
* **Language:** German
* **Estimated Latency:** ~300 ms
* **Estimated Cost:** ~$0.01/min

---

## Language Model (LLM)

* **Provider:** Google
* **Model:** Gemini 3.5 Flash
* **Estimated Latency:** ~930 ms
* **Estimated Cost:** ~$0.013/min

---

## Voice

* **Provider:** ElevenLabs
* **Model:** Eleven Turbo v2.5
* **Voice ID:** SJJe86Va82zRzg6zi2dX
* **Estimated Latency:** ~490 ms
* **Estimated Cost:** ~$0.036/min

---

## First Message

Assistant speaks first.

```
Hallo, hier ist Lisa vom Kiezkraft Salon. Wie kann ich Ihnen helfen?
```

---

## Supported Languages

The assistant automatically detects and switches between languages during the conversation.

Supported languages include:

* German
* English
* Turkish
* Arabic
* Russian
* Polish

---

## Connected Tools

* `check_availability`
* `book_appointment`
* `get_faq_answer`
* `take_message`

---

## Business Information

* Business: Kiezkraft Barbershop
* Address: Musterstr. 1, 10115 Berlin
* Opening Hours:

  * Monday–Friday: 09:00–19:00
  * Saturday: 09:00–16:00
  * Sunday: Closed

---

## Notes

* Assistant responds naturally with short conversational replies.
* Availability is checked before confirming appointments.
* Unknown questions are handled through the FAQ tool.
* If the assistant cannot resolve a request, it records the caller's details and creates a message for a callback.
* API keys, credentials, and environment variables are intentionally excluded from this repository.
