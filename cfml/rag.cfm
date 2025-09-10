<cfparam name="form.question" default="" />
<cfset userPrompt = trim(form.question) />

<cfif len(userPrompt) EQ 0>
  <cfoutput>Please ask a valid question.</cfoutput>
  <cfabort>
</cfif>

<!-- Step 1: Embed user question -->
<cfhttp url="https://api.openai.com/v1/embeddings" method="post">
  <cfhttpparam type="header" name="Authorization" value="Bearer #application.apiKey#" />
  <cfhttpparam type="header" name="Content-Type" value="application/json" />
  <cfhttpparam type="body" value='{"model": "text-embedding-3-small", "input": "#Replace(userPrompt, '"', '""', 'all')#"}' />
</cfhttp>
<cfset embedJSON = DeserializeJSON(cfhttp.filecontent) />
<cfset embedding = embedJSON.data[1].embedding />
<cfset embStr = "[" & ArrayToList(embedding, ",") & "]" />

<!-- Step 2: Retrieve related chunks -->
<cfquery name="relatedChunks">
  SELECT chunk_text,
         embedding <-> <cfqueryparam value="#embStr#" cfsqltype="cf_sql_varchar">::vector AS distance
  FROM rag_chunks
  ORDER BY distance ASC
  LIMIT 5
</cfquery>

<cfset contextText = "" />
<cfloop query="relatedChunks">
  <cfset contextText &= chunk_text & chr(10) />
</cfloop>
<cfset prompt = "Use the following context to answer the question.

" & contextText & "

Question: " & userPrompt />


<!-- Step 3: Ask GPT -->
<cfhttp url="https://api.openai.com/v1/chat/completions" method="post">
  <cfhttpparam type="header" name="Authorization" value="Bearer #application.apiKey#" />
  <cfhttpparam type="header" name="Content-Type" value="application/json" />
  <cfset messages = [
      { "role": "system", "content": "You are an assistant answering only based on the provided text chunks. If you don't find an answer in the chunks, respond with 'No relevant information found'." },
      { "role": "user", "content": prompt }
    ] />
  <cfset body = {
      "model": "gpt-4",
      "messages": messages
    } />
  <cfhttpparam type="body" value="#SerializeJSON(body)#" />
</cfhttp>

<cfset gptResponse = DeserializeJSON(cfhttp.fileContent) />
<cfif structKeyExists(gptResponse, "choices")>
  <cfoutput>#gptResponse.choices[1].message.content#</cfoutput>
<cfelse>
  <cfdump var="#gptResponse#" label="OpenAI API Error" />
</cfif>
