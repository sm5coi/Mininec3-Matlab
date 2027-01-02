function s = SWR(Z,Z0)
% Ståendevågförhållandet för impedansen Z mot den reella impedansen Z0.
% Inf om källan tar emot effekt (R <= 0), vilket kan hända med flera källor.
rho = abs((Z-Z0)./(Z+Z0));
s = (1+rho)./(1-rho);
s(real(Z) <= 0) = Inf;
end
