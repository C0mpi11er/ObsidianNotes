
---
tags:
  - security/web
  - vulnerability
  - mass-assignment
  - exploitation
  - pentesting
aliases:
  - Mass Assignment Vulnerability
  - Web Mass Assignment
created: 2026-08-19
updated: 2026-08-19
---

# Web Mass Assignment Vulnerabilities

##  Overview
**Mass Assignment** is a security vulnerability where attackers can modify model attributes by injecting unauthorized parameters into HTTP requests, bypassing intended access controls.

> [!INFO] Core Concept
> Frameworks allow developers to insert entire sets of user data directly into objects/databases. Without proper whitelisting, attackers can add/modify protected fields.

---

## 🎯 Key Characteristics

| Aspect | Description |
|--------|-------------|
| **Type** | Authorization Bypass / Data Manipulation |
| **Impact** | Privilege escalation, data theft, unauthorized modifications |
| **Root Cause** | Missing input validation/whitelisting |
| **Common In** | Ruby on Rails, Laravel, Django, Express.js |

---

## 🔍 How It Works

### Normal Flow
```
User Form → Framework → Database Object
(username, email) → Mass Assign → Save
```

### Attack Flow
```
Attacker Form → Framework → Database Object
(username, email, admin=true) → Mass Assign → Save
                                      ↑
                              UNAUTHORIZED FIELD
```

> [!WARNING] The Danger
> If `admin` field exists in database but isn't protected, the framework will accept it!

---

## 💥 Exploitation Examples

### Ruby on Rails Example

**Vulnerable Code:**
```ruby
class User < ActiveRecord::Base
  attr_accessible :username, :email
  # admin field NOT protected!
end
```

**Malicious Request:**
```javascript
{
  "user": {
    "username": "hacker",
    "email": "hacker@example.com",
    "admin": true  // ← INJECTED FIELD
  }
}
```

### Python/Flask Example (HTB Case)

**Vulnerable Code:**
```python
try:
  if request.form['confirmed']:
    cond = True  # ← Checks existence, not value!
except:
  cond = False

cur.execute('INSERT INTO users VALUES(?,?,?)', 
            (username, password, cond))
```

**Exploit Steps:**
1. Intercept registration request with Burp Suite
2. Add hidden parameter: `confirmed=test`
3. Server sets `cond=True`
4. Account auto-approved without admin review

> [!EXAMPLE] Burp Suite Payload
> ```
> POST /register
> username=new&password=test&confirmed=test
> ```

---

## 🛡️ Prevention Methods

### ✅ Ruby on Rails - Strong Parameters
```ruby
class UsersController < ApplicationController
  def create
    @user = User.new(user_params)  # ← Only permitted fields
    @user.save
  end

  private
  def user_params
    params.require(:user).permit(:username, :email)
    # ← WHITELIST: Only these fields allowed
  end
end
```

### ✅ Python/Flask - Explicit Assignment
```python
# ❌ VULNERABLE
user = User(**request.form)

# ✅ SECURE
user = User(
    username=request.form['username'],
    email=request.form['email']
    # ← Explicitly define allowed fields
)
```

### ✅ General Best Practices
- [ ] **Whitelist** allowed fields (never blacklist)
- [ ] Use framework's built-in protection (Strong Parameters, etc.)
- [ ] Never directly bind user input to database models
- [ ] Validate and sanitize ALL input
- [ ] Review code for mass assignment patterns

---

## 🧪 Testing Checklist

> [!TIP] Enumeration Steps
1. **Identify** frameworks in use (Rails, Laravel, etc.)
2. **Review** source code for mass assignment patterns
3. **Intercept** registration/update requests
4. **Inject** common fields:
   - `admin=true`
   - `role=admin`
   - `isVerified=true`
   - `approved=1`
   - `privilege=99`
5. **Test** if injected values persist in database
6. **Verify** privilege escalation works

---

## 📚 Related Vulnerabilities
- [[Insecure Direct Object References (IDOR)]]
- [[Parameter Tampering]]
- [[Broken Access Control]]
- [[SQL Injection]]

---

## 🔗 Resources
- [OWASP Mass Assignment](https://owasp.org/www-community/Security_Misconfiguration)
- [Rails Strong Parameters Guide](https://guides.rubyonrails.org/security.html#mass-assignment)

---

##  Notes
- Always assume user input is malicious
- Frameworks make mass assignment easy but dangerous
- Defense in depth: validate at multiple layers
- Regular code audits for mass assignment patterns

---

**Status:** #security/vulnerability #web-app #pentesting
**Difficulty:** ⭐☆☆☆ (Medium-Low)
**CVSS Impact:** High (Privilege Escalation)
```

**How to use this in Obsidian:**
1. Copy the entire content above
2. Create a new note in Obsidian
3. Paste the content
4. The frontmatter (between `---`) will automatically create tags and metadata
5. Callouts (`> [!INFO]`, `> [!WARNING]`, etc.) will render as colored boxes
6. You can link to other notes using `[[Note Name]]` syntax
7. The tags will help you find this note in graph view and searches