using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace PreprocessDataStocks.CandleConsumerModule.TickConsumerModule
{
    internal class AccountManagerFactory
    {
        public IAccountManager GetAccountManager(string exchange)
        {
            switch (exchange)
            {
                case "tweldaC":
                case "tweldaL":
                case "tweldaLT":
                case "oandaL":
                    return ForexAccountManager.Instant;
                default:
                    throw new ArgumentException("Invalid product type");
            }
        }
    }
}
