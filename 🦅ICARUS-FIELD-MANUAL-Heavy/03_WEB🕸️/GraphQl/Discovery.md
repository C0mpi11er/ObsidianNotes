Here is the simplified, clear, and structured breakdown of the "Information Disclosure" lecture, formatted specifically for your Obsidian vault and OSCP Master Checklist.

***

# Information Disclosure in GraphQL

> [!TLDR] 
> **Introspection** is GraphQL’s built-in "self-documentation" feature. If left enabled in production, it allows anyone to query the API for its entire internal structure (all objects, fields, queries, and mutations). For a pentester, this is like finding the complete architectural blueprints of a building before attempting to break in. It eliminates guesswork and directly reveals hidden attack vectors.

---

## Mission Control (Core Concepts)

> [!INFO] **The "Double Underscore" Rule**
> In GraphQL, any field or type that starts with `__` (double underscore) is reserved for system-level introspection. You cannot name your own custom fields with `__`. This makes it incredibly easy to spot introspection queries in traffic or documentation.

---

## Step-by-Step Breakdown: Enumeration & Introspection

### 1. Fingerprinting the GraphQL Engine
Different GraphQL engines (e.g., Graphene, Apollo, Express-GraphQL) have different default configurations, error messages, and known vulnerabilities. 
> [!NOTE] **Tool: `graphw00f`**
> This Python tool sends a mix of valid and malformed queries to observe how the backend responds, allowing it to fingerprint the engine.
> ```bash
> python3 main.py -d -f -t http://<TARGET_IP>
> ```
> **Output Value:** It identifies the engine (e.g., `Graphene`) and provides a direct link to the **GraphQL Threat Matrix**, which tells you exactly what security features are missing (e.g., "Query Depth Limit not supported").

### 2. Discovering the GraphiQL Interface
Often, developers leave the **GraphiQL** interface enabled in production. This is an interactive, web-based IDE for GraphQL (usually found by visiting `/graphql` in a browser).
> [!SUCCESS] **Why this matters:** 
> GraphiQL provides auto-complete and syntax highlighting. It is *much* easier to craft and test complex queries here than by manually formatting JSON in Burp Suite.

### 3. Manual Introspection Queries
You can manually query the schema to piece together the database structure. 

> [!EXAMPLE] **Step A: Find all available Types**
> This reveals both default types (like `String`, `Int`) and custom backend types (like `UserObject`).
> ```graphql
> {
>   __schema {
>     types { name }
>   }
> }
> ```

> [!EXAMPLE] **Step B: Find all Fields for a Specific Type**
> Once you know `UserObject` exists, ask what data it holds. This is where you might discover sensitive fields like `password` or `role`.
> ```graphql
> {
>   __type(name: "UserObject") {
>     name
>     fields {
>       name
>       type { name kind }
>     }
>   }
> }
> ```

> [!EXAMPLE] **Step C: Find all Available Queries**
> This tells you what actions you can actually perform (e.g., `users`, `posts`, `login`).
> ```graphql
> {
>   __schema {
>     queryType {
>       fields { name description }
>     }
>   }
> }
> ```

### 4. The "Mega" Dump & Visualization
Instead of running small queries one by one, you can run a massive, pre-built **Introspection Query** (provided in the lecture) that dumps *everything* at once: types, fields, arguments, and deprecated items.

> [!ATTENTION] **Handling the Data Dump**
> The raw JSON output of a full introspection query is massive and unreadable. 
> **Solution:** Copy the entire JSON response and paste it into **GraphQL-Voyager** (e.g., `graphql-kit.com/graphql-voyager`). 
> This tool renders the schema as a beautiful, interactive node graph, showing exactly how `UserObject` connects to `PostObject`, making hidden relationships immediately obvious.
```http
query IntrospectionQuery {
      __schema {
        queryType { name }
        mutationType { name }
        subscriptionType { name }
        types {
          ...FullType
        }
        directives {
          name
          description
          
          locations
          args {
            ...InputValue
          }
        }
      }
    }

    fragment FullType on __Type {
      kind
      name
      description
      
      fields(includeDeprecated: true) {
        name
        description
        args {
          ...InputValue
        }
        type {
          ...TypeRef
        }
        isDeprecated
        deprecationReason
      }
      inputFields {
        ...InputValue
      }
      interfaces {
        ...TypeRef
      }
      enumValues(includeDeprecated: true) {
        name
        description
        isDeprecated
        deprecationReason
      }
      possibleTypes {
        ...TypeRef
      }
    }

    fragment InputValue on __InputValue {
      name
      description
      type { ...TypeRef }
      defaultValue
    }

    fragment TypeRef on __Type {
      kind
      name
      ofType {
        kind
        name
        ofType {
          kind
          name
          ofType {
            kind
            name
            ofType {
              kind
              name
              ofType {
                kind
                name
                ofType {
                  kind
                  name
                  ofType {
                    kind
                    name
                  }
                }
              }
            }
          }
        }
      }
    }


```
---

## Security Implications (Why Pentesters Care)

> [!DANGER] **The Blueprint Leak**
> Introspection should **never** be enabled in a production environment. If it is, the developer has essentially handed you a map of all sensitive data fields. If a `password` or `api_key` field exists in the schema, your next step is to simply query it and see if the backend actually enforces authorization checks (it often doesn't).

> [!WARNING] **Fallback Enumeration**
> If introspection is *disabled*, do not give up. You can still enumerate by:
> 1. Observing normal frontend traffic to guess query/field names.
> 2. Triggering verbose error messages by sending malformed queries (e.g., asking for a field that doesn't exist, which might cause the server to list the fields that *do* exist in the error response).

---

## OSCP Master Checklist: GraphQL Information Disclosure

> [!CHECK] **Add these to your Web/API Enumeration Checklist:**
> - [ ] **Fingerprint Engine:** Run `graphw00f` (`python3 main.py -d -f -t http://<IP>`) to identify the GraphQL engine and consult the GraphQL Threat Matrix for specific weaknesses.
> - [ ] **Check for GraphiQL:** Navigate to `/graphql` in a browser to see if the interactive IDE is exposed.
> - [ ] **Test Introspection:** Run a basic `__schema` query to check if introspection is enabled.
> - [ ] **Map Custom Types:** If enabled, query `__type(name: "UserObject")` (or similar) to hunt for sensitive fields (`password`, `email`, `role`, `token`).
> - [ ] **Full Schema Dump:** Run the standard "Mega" Introspection Query to get the complete schema.
> - [ ] **Visualize:** Paste the JSON dump into **GraphQL-Voyager** to visually map relationships and identify hidden attack paths.
> - [ ] **Blind Fallback:** If introspection is disabled, review proxy history for query names and intentionally trigger errors to leak schema information.

> [!DONE] **Lecture Complete**
> You now know how to identify the GraphQL engine, leverage the GraphiQL interface, and use introspection queries to completely map out the backend schema for targeted attacks.