// Which SQL username is which persona (for Power BI and other SQL tools)
const SQL_USERS = {
  admin:    { role: "admin" },
  manager1: { role: "store_manager", store_id: 1 },
  analyst:  { role: "analyst" },
};

module.exports = {
  // Token or SQL login → group (same as before)
  contextToGroups: ({ securityContext }) => {
    return securityContext.role ? [securityContext.role] : [];
  },

  // SQL login → security context
  checkSqlAuth: (req, username) => {
    const context = SQL_USERS[username];
    if (!context) {
      throw new Error("Incorrect user name or password");
    }
    return {
      password: process.env.CUBEJS_SQL_PASSWORD,
      securityContext: context,
    };
  },
};