#!/usr/bin/env julia
using Distributions
function pnorm(x)
    cdf(Normal(), x)
end

function p2norm(x)
    pnorm(x)-pnorm(-x)
end

function qnorm(x)
    quantile(Normal(), x)
end

function q2norm(x)
    quantile(Normal(), 1-(1-x)/2)
end

function qnormg(x, mu, sigma)
    quantile(Normal(mu, sigma), x)
end

function q2normg(x, mu, sigma)
    quantile(Normal(mu, sigma), 1-(1-x)/2)
end

# Open LiveServer / Franklin.serve() URLs in Antigravity's VS Browser when inside Antigravity
push!(Base.package_callbacks, function (pkgid::Base.PkgId)
    pkgid.name == "LiveServer" || return
    ls = get(Base.loaded_modules, pkgid, nothing)
    ls === nothing && return
    @eval ls function open_in_default_browser(url::AbstractString)::Bool
        # First try explicit env var, then auto-discover socket in /tmp
        sock_path = get(ENV, "FRANKLIN_VS_BROWSER_SOCK", "")
        if isempty(sock_path)
            candidates = filter(issocket, [
                joinpath("/tmp", f)
                for f in readdir("/tmp")
                if startswith(f, "franklin-vs-browser-") && endswith(f, ".sock")
            ])
            isempty(candidates) || (sock_path = first(candidates))
        end
        if !isempty(sock_path) && issocket(sock_path)
            try
                Sockets = Base.require(Base.PkgId(Base.UUID("6462fe0b-24de-5631-8697-dd941f90decc"), "Sockets"))
                io = Sockets.connect(sock_path)
                try
                    write(io, string(url, "\n"))
                    flush(io)
                    try
                        readline(io)
                    catch
                    end
                finally
                    close(io)
                end
                return true
            catch
            end
        end
        try
            if Sys.isapple()
                Base.run(`open $url`)
                true
            elseif Sys.iswindows() || detectwsl()
                Base.run(`cmd.exe /s /c start "" /b $url`)
                true
            elseif Sys.islinux()
                Base.run(`xdg-open $url`)
                true
            else
                false
            end
        catch
            false
        end
    end
end)
