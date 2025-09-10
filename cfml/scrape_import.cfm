<html>
<head>
  <title>Scrape & Import</title>
  <link href="https://cdn.jsdelivr.net/npm/tailwindcss@2.2.19/dist/tailwind.min.css" rel="stylesheet">
</head>
<body class="bg-gray-50">
  <cfinclude template="/cfml/_nav.cfm" />
  <div class="container mx-auto max-w-5xl p-6">
    <h1 class="text-2xl font-bold mb-4">Scrape & Import</h1>
    <form action="scrape_import.cfm" method="post" class="mb-6">
      <label class="block text-sm font-medium mb-1">Enter URLs (one per line) or a sitemap URL:</label>
      <textarea name="inputURLs" rows="5" class="w-full border rounded p-2" placeholder="https://example.com/"></textarea>
      <button type="submit" class="mt-2 bg-blue-600 text-white px-4 py-2 rounded hover:bg-blue-700">Start Scrape</button>
    </form>

    <cfsetting requesttimeout="300" />
    <cfparam name="form.inputURLs" default="" />
    <cfif len(trim(form.inputURLs))>
      <cfset jsoup = createObject("java", "org.jsoup.Jsoup") />
      <cfset urlList = [] />
      <cfif form.inputURLs contains "sitemap">
        <cfhttp url="#form.inputURLs#" method="get" timeout="20" />
        <cfset sitemap = xmlParse(cfhttp.fileContent) />
        <cfloop array="#xmlSearch(sitemap, '//url/loc')#" index="u">
          <cfset arrayAppend(urlList, u.xmlText) />
        </cfloop>
      <cfelse>
        <cfset urlList = listToArray(form.inputURLs, chr(10)) />
      </cfif>
      <cfset maxUrls = 20 />
      <cfif arrayLen(urlList) GT maxUrls>
        <cfset urlList = arraySlice(urlList, 1, maxUrls) />
      </cfif>

      <cfset scrapeResults = [] />
      <cfloop array="#urlList#" index="urlIndex">
        <cftry>
          <cfset doc = jsoup.connect(trim(urlIndex)).userAgent("Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/125 Safari/537.36").timeout(30000).get() />
          <cfset pageTitle = doc.title().toString()>
          <cfset text = doc.select("body").text() />
          <cfif len(text) lte 200>
            <cfset arrayAppend(scrapeResults, "Skipped (Too short): #urlIndex#") />
            <cfcontinue>
          </cfif>
          <cfset wordArray = listToArray(text, " ") />
          <cfset chunkSize = 500 />
          <cfset chunks = [] />
          <cfloop from="1" to="#arrayLen(wordArray)#" step="#chunkSize#" index="currentRow">
            <cfset length = min(chunkSize, arrayLen(wordArray) - currentRow + 1)>
            <cfset chunk = arraySlice(wordArray, currentRow, length)>
            <cfset arrayAppend(chunks, arrayToList(chunk, " "))>
          </cfloop>
          <cfset batchSize = 20 />
          <cfset pending = [] />
          <cfloop array="#chunks#" index="chunkText">
            <cfquery name="checkDup">
              SELECT 1 FROM rag_chunks
              WHERE chunk_text = <cfqueryparam value="#chunkText#" cfsqltype="cf_sql_varchar">
              AND source_name = <cfqueryparam value="#urlIndex#" cfsqltype="cf_sql_varchar">
            </cfquery>
            <cfif checkDup.recordCount EQ 0>
              <cfset arrayAppend(pending, chunkText) />
              <cfif arrayLen(pending) GTE batchSize>
                <cfset bodyStruct = {
                  "model" = "text-embedding-3-small",
                  "input" = pending
                } />
                <cfhttp url="https://api.openai.com/v1/embeddings" method="post" timeout="60">
                  <cfhttpparam type="header" name="Authorization" value="Bearer  #application.apiKey#" />
                  <cfhttpparam type="header" name="Content-Type" value="application/json" />
                  <cfhttpparam type="body" value="#serializeJSON(bodyStruct)#" />
                </cfhttp>
                <cfset embedResult = DeserializeJSON(cfhttp.filecontent) />
                <cfif structKeyExists(embedResult, "data")>
                  <cfloop from="1" to="#arrayLen(pending)#" index="i">
                    <cfset chunkTextNow = pending[i] />
                    <cfset embedding = "[" & ArrayToList(embedResult.data[i].embedding, ",") & "]" />
                    <cfquery>
                      INSERT INTO rag_chunks (chunk_text, embedding, source_type, source_name)
                      VALUES (
                        <cfqueryparam value="#chunkTextNow#" cfsqltype="cf_sql_varchar">,
                        <cfqueryparam value="#embedding#" cfsqltype="cf_sql_varchar">::vector,
                        'web',
                        <cfqueryparam value="#urlIndex#" cfsqltype="cf_sql_varchar">
                      )
                    </cfquery>
                  </cfloop>
                <cfelse>
                  <cfset arrayAppend(scrapeResults, "OpenAI error at #urlIndex#: #serializeJSON(embedResult)#") />
                </cfif>
                <cfset pending = [] />
                <cfset sleep(400) />
              </cfif>
            </cfif>
          </cfloop>
          <cfif arrayLen(pending) GT 0>
            <cfset bodyStruct = {
              "model" = "text-embedding-3-small",
              "input" = pending
            } />
            <cfhttp url="https://api.openai.com/v1/embeddings" method="post" timeout="60">
              <cfhttpparam type="header" name="Authorization" value="Bearer  #application.apiKey#" />
              <cfhttpparam type="header" name="Content-Type" value="application/json" />
              <cfhttpparam type="body" value="#serializeJSON(bodyStruct)#" />
            </cfhttp>
            <cfset embedResult = DeserializeJSON(cfhttp.filecontent) />
            <cfif structKeyExists(embedResult, "data")>
              <cfloop from="1" to="#arrayLen(pending)#" index="i">
                <cfset chunkTextNow = pending[i] />
                <cfset embedding = "[" & ArrayToList(embedResult.data[i].embedding, ",") & "]" />
                <cfquery>
                  INSERT INTO rag_chunks (chunk_text, embedding, source_type, source_name)
                  VALUES (
                    <cfqueryparam value="#chunkTextNow#" cfsqltype="cf_sql_varchar">,
                    <cfqueryparam value="#embedding#" cfsqltype="cf_sql_varchar">::vector,
                    'web',
                    <cfqueryparam value="#urlIndex#" cfsqltype="cf_sql_varchar">
                  )
                </cfquery>
              </cfloop>
            <cfelse>
              <cfset arrayAppend(scrapeResults, "OpenAI error at #urlIndex#: #serializeJSON(embedResult)#") />
            </cfif>
          </cfif>
          <cfset arrayAppend(scrapeResults, "Processed: #urlIndex#") />
          <cfcatch>
            <cfset arrayAppend(scrapeResults, "Error at #urlIndex#: #serializeJSON(cfcatch)#") />
          </cfcatch>
        </cftry>
      </cfloop>
      <cfoutput>
        <div class="mt-6">
          <p class="font-bold">Web scraping completed:</p>
          <ul class="list-disc pl-6">
            <cfloop array="#scrapeResults#" index="item">
              <li>#item#</li>
            </cfloop>
          </ul>
        </div>
      </cfoutput>
    </cfif>
  </div>
</body>
</html>
