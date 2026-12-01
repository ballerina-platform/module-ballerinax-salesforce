// Copyright (c) 2026 WSO2 LLC. (http://www.wso2.org) All Rights Reserved.
//
// WSO2 LLC. licenses this file to you under the Apache License,
// Version 2.0 (the "License"); you may not use this file except
// in compliance with the License.
// You may obtain a copy of the License at
//
// http://www.apache.org/licenses/LICENSE-2.0
//
// Unless required by applicable law or agreed to in writing,
// software distributed under the License is distributed on an
// "AS IS" BASIS, WITHOUT WARRANTIES OR CONDITIONS OF ANY
// KIND, either express or implied.  See the License for the
// specific language governing permissions and limitations
// under the License.
//
import ballerina/log;
import ballerina/test;

type ContactId record {
    string Id;
};

// The tests in this module create Contacts and remove them again in the delete tests. If an earlier
// run was aborted or failed half way, those Contacts stay in the shared test org and the Salesforce
// duplicate rules then reject the next run's inserts with DUPLICATES_DETECTED. Remove any such
// leftovers before the suite starts. Every Contact these tests create has a "Professor Level 0N" Title
// (Description is a long text field and cannot be used in a SOQL filter).
@test:BeforeSuite
function cleanupLeftoverContacts() {
    log:printInfo("restClient -> cleanup leftover bulk test Contacts");
    // Best effort: a failed cleanup must not stop the suite or hide the real test results.
    string[]|error ids = findLeftoverContactIds();
    if ids is error {
        log:printWarn("Could not query leftover Contacts: " + ids.message());
        return;
    }
    int removed = 0;
    foreach string id in ids {
        error? result = restClient->delete("Contact", id);
        if result is error {
            log:printWarn("Could not delete leftover Contact " + id + ": " + result.message());
        } else {
            removed += 1;
        }
    }
    log:printInfo("Removed " + removed.toString() + " of " + ids.length().toString()
        + " leftover bulk test Contact(s)");
}

function findLeftoverContactIds() returns string[]|error {
    stream<ContactId, error?> leftovers = check restClient->query(
        "SELECT Id FROM Contact WHERE Title LIKE 'Professor Level 0%'");
    string[] ids = [];
    check from ContactId c in leftovers
        do {
            ids.push(c.Id);
        };
    return ids;
}
