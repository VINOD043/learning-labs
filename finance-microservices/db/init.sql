-- USERS (Authentication)
CREATE TABLE users (
    user_id      SERIAL PRIMARY KEY,
    username     VARCHAR(100) UNIQUE NOT NULL,
    password     VARCHAR(255) NOT NULL,
    role         VARCHAR(50) NOT NULL, -- PortfolioManager, RetailInvestor, InstitutionalInvestor
    created_by   VARCHAR(50) NOT NULL,
    created_on   TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_by   VARCHAR(50),
    updated_on   TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    version      INT NOT NULL DEFAULT 1
);

CREATE INDEX idx_users_username ON users(username);


-- STOCKS
CREATE TABLE stocks (
    stock_id     SERIAL PRIMARY KEY,
    symbol       VARCHAR(20) NOT NULL UNIQUE,
    name         VARCHAR(255) NOT NULL,
    price        DECIMAL(15,2) NOT NULL,
    created_by   VARCHAR(50) NOT NULL,
    created_on   TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_by   VARCHAR(50),
    updated_on   TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    version      INT NOT NULL DEFAULT 1
);

CREATE INDEX idx_stocks_symbol ON stocks(symbol);


-- STOCK HISTORY (partitioned by month)
CREATE TABLE stock_history (
    history_id   SERIAL,
    stock_id     INT NOT NULL REFERENCES stocks(stock_id),
    trade_date   DATE NOT NULL,
    price        DECIMAL(15,2) NOT NULL,
    volume       BIGINT,
    created_by   VARCHAR(50) NOT NULL,
    created_on   TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_by   VARCHAR(50),
    updated_on   TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    version      INT NOT NULL DEFAULT 1,
    PRIMARY KEY (history_id, trade_date)
) PARTITION BY RANGE (trade_date);

-- Example partitions (you can add monthly as needed)
CREATE TABLE stock_history_2025_01 PARTITION OF stock_history
FOR VALUES FROM ('2025-01-01') TO ('2025-02-01');

CREATE TABLE stock_history_2025_02 PARTITION OF stock_history
FOR VALUES FROM ('2025-02-01') TO ('2025-03-01');



-- MUTUAL FUNDS
CREATE TABLE mutual_funds (
    mf_id        SERIAL PRIMARY KEY,
    fund_code    VARCHAR(50) UNIQUE NOT NULL,
    name         VARCHAR(255) NOT NULL,
    category     VARCHAR(100),
    nav          DECIMAL(15,4) NOT NULL,
    created_by   VARCHAR(50) NOT NULL,
    created_on   TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_by   VARCHAR(50),
    updated_on   TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    version      INT NOT NULL DEFAULT 1
);

CREATE INDEX idx_mf_fund_code ON mutual_funds(fund_code);


-- MUTUAL FUND HISTORY
CREATE TABLE mutual_fund_history (
    history_id   SERIAL,
    mf_id        INT NOT NULL REFERENCES mutual_funds(mf_id),
    nav_date     DATE NOT NULL,
    nav_value    DECIMAL(15,4) NOT NULL,
    created_by   VARCHAR(50) NOT NULL,
    created_on   TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_by   VARCHAR(50),
    updated_on   TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    version      INT NOT NULL DEFAULT 1,
    PRIMARY KEY (history_id, nav_date)
) PARTITION BY RANGE (nav_date);

CREATE TABLE mf_history_2025_01 PARTITION OF mutual_fund_history
FOR VALUES FROM ('2025-01-01') TO ('2025-02-01');

CREATE TABLE mf_history_2025_02 PARTITION OF mutual_fund_history
FOR VALUES FROM ('2025-02-01') TO ('2025-03-01');



-- PORTFOLIO
CREATE TABLE portfolios (
    portfolio_id SERIAL PRIMARY KEY,
    user_id      INT NOT NULL REFERENCES users(user_id),
    name         VARCHAR(255) NOT NULL,
    created_by   VARCHAR(50) NOT NULL,
    created_on   TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_by   VARCHAR(50),
    updated_on   TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    version      INT NOT NULL DEFAULT 1
);

CREATE INDEX idx_portfolio_user ON portfolios(user_id);


-- PORTFOLIO HOLDINGS
CREATE TABLE portfolio_holdings (
    holding_id   SERIAL PRIMARY KEY,
    portfolio_id INT NOT NULL REFERENCES portfolios(portfolio_id),
    stock_id     INT REFERENCES stocks(stock_id),
    mf_id        INT REFERENCES mutual_funds(mf_id),
    quantity     DECIMAL(15,2) NOT NULL,
    created_by   VARCHAR(50) NOT NULL,
    created_on   TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_by   VARCHAR(50),
    updated_on   TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    version      INT NOT NULL DEFAULT 1
);

CREATE INDEX idx_holdings_portfolio ON portfolio_holdings(portfolio_id);
