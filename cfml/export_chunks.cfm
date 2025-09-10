<cfparam name="form.startDate" default="" />
<cfparam name="form.endDate" default="" />
<cfparam name="form.sourceType" default="" />

<cfset whereClauses = [] />
<cfif len(trim(form.startDate))>
  <cfset arrayAppend(whereClauses, "created_at >= <cfqueryparam value='#form.startDate#' cfsqltype='cf_sql_date'>") />
</cfif>
<cfif len(trim(form.endDate))>
  <cfset arrayAppend(whereClauses, "created_at <= <cfqueryparam value='#form.endDate#' cfsqltype='cf_sql_date'>") />
</cfif>
<cfif len(trim(form.sourceType))>
  <cfset arrayAppend(whereClauses, "source_type = <cfqueryparam value='#form.sourceType#' cfsqltype='cf_sql_varchar'>") />
</cfif>

<cfset whereSQL = (arrayLen(whereClauses) > 0) ? "WHERE " & arrayToList(whereClauses, " AND ") : "" />

<cfquery name="qChunks">
  SELECT id, chunk_text, source_type, source_name, created_at
  FROM rag_chunks
  #preserveSingleQuotes(whereSQL)#
  ORDER BY created_at DESC
</cfquery>

<cfheader name="Content-Disposition" value="attachment; filename=rag_chunks_filtered.csv" />
<cfcontent type="text/csv" />

<cfoutput>
"id","chunk_text","source_type","source_name","created_at"
</cfoutput>
<cfloop query="qChunks">
  <cfset safeText = Replace(qChunks.chunk_text, '"', '""', "all") />
  <cfoutput>
"#qChunks.id#","#safeText#","#qChunks.source_type#","#qChunks.source_name#","#dateFormat(qChunks.created_at, 'yyyy-mm-dd')# #timeFormat(qChunks.created_at, 'HH:mm:ss')#"
</cfoutput>
</cfloop>
<cfabort>
