<cfset currentPath = CGI.SCRIPT_NAME />
<div class="bg-white border-b">
  <div class="container mx-auto max-w-5xl px-4 py-3 flex items-center justify-between">
    <a href="/index.cfm" class="text-xl font-semibold">RAG ChatBot</a>
    <nav class="space-x-4 text-sm">
      <a href="/index.cfm" class="hover:underline <cfif currentPath EQ "/index.cfm">font-bold</cfif>">Chat</a>
      <a href="/cfml/dashboard.cfm" class="hover:underline <cfif currentPath CONTAINS "/cfml/dashboard.cfm">font-bold</cfif>">Dashboard</a>
      <a href="/cfml/upload.cfm" class="hover:underline <cfif currentPath CONTAINS "/cfml/upload.cfm">font-bold</cfif>">Upload</a>
      <a href="/cfml/scrape_import.cfm" class="hover:underline <cfif currentPath CONTAINS "/cfml/scrape_import.cfm">font-bold</cfif>">Scrape</a>
      <a href="/cfml/reset.cfm" class="hover:underline text-red-600">Reset</a>
    </nav>
  </div>
</div>

